# Module 6: Advanced Topics (PPO & Customization)

We've mastered DQN (Off-Policy). Now let's tackle **On-Policy** methods with PPO (Proximal Policy Optimization)—the most widely used algorithm in practice, including for training LLMs with RLHF.

---

## Conceptual Background

### Why PPO? DQN Limitations

DQN works great for **discrete actions** (push left or right). But what about:
- Robotic control (continuous torque values)
- Game playing (analog stick inputs)
- Any task with continuous action spaces?

DQN struggles because `argmax` over infinite continuous actions is intractable.

**Solution:** Instead of learning Q-values, directly learn a **policy** π(a|s).

### Policy Gradient Methods

The core idea: parameterize the policy directly and optimize it.

```
Policy: π_θ(a|s) = Neural Network that outputs action probabilities
Goal:   Maximize expected return J(θ) = E[Σ γᵗ rₜ]
```

**Policy Gradient Theorem:**
```
∇J(θ) = E[∇log π_θ(a|s) · A(s,a)]
```

Where A(s,a) is the **advantage**: "how much better was this action than average?"

### The Problem with Vanilla Policy Gradients

Policy gradients are **unstable**:
- Large updates can destroy a good policy
- Small updates are slow
- Trust region is hard to define

### PPO: Stable Policy Updates

PPO constrains how much the policy can change per update:

```
ratio = π_θ(a|s) / π_θ_old(a|s)    # How much did the policy change?

L_CLIP = min(
    ratio · A,                      # Normal policy gradient
    clip(ratio, 1-ε, 1+ε) · A      # Clipped version
)
```

**Intuition:**
- If `ratio` is too far from 1.0 (policy changed too much), clip it
- This prevents destructive large updates
- Typical ε = 0.2 (allow 20% change max)

```
                L_CLIP
                  │
                  │      ╱───── unclipped
                  │    ╱
                  │  ╱
            ──────┼──────────────▶ ratio
           0.8    1.0   1.2
           └──────┴──────┘
            clipping region
```

### Actor-Critic Architecture

PPO uses two networks:

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│   State ──▶ Shared Backbone ──┬──▶ Policy Head (Actor)     │
│             (optional)        │    outputs: action dist.    │
│                               │                             │
│                               └──▶ Value Head (Critic)      │
│                                    outputs: V(s)            │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

- **Actor (Policy):** Outputs a probability distribution over actions
- **Critic (Value):** Estimates V(s) to compute advantages

### Generalized Advantage Estimation (GAE)

Computing advantages naively is high variance. GAE smooths them:

```
A_t = δ_t + (γλ)δ_{t+1} + (γλ)²δ_{t+2} + ...

where δ_t = r_t + γV(s_{t+1}) - V(s_t)   (TD error)
```

- λ = 0: Use only immediate TD error (low variance, high bias)
- λ = 1: Use full returns (high variance, low bias)
- λ = 0.95: Typical value (good balance)

---

## 1. Setup

```python
import torch
import torch.nn as nn
from tensordict.nn import TensorDictModule, TensorDictSequential
from tensordict.nn.distributions import NormalParamExtractor
from torchrl.envs import GymEnv, TransformedEnv, Compose, DoubleToFloat, StepCounter
from torchrl.modules import ProbabilisticActor, ValueOperator, TanhNormal
from torchrl.collectors import SyncDataCollector
from torchrl.objectives import ClipPPOLoss
from torchrl.objectives.value import GAE
from torch.optim import Adam
```

## 2. Environment (Continuous Control)

Let's use `Pendulum-v1`—a classic continuous control task.

```python
# Create environment
base_env = GymEnv("Pendulum-v1")
env = TransformedEnv(
    base_env,
    Compose(
        DoubleToFloat(),
        StepCounter()
    )
)

print("Observation shape:", env.observation_spec["observation"].shape)
print("Action shape:", env.action_spec.shape)  # Continuous!
print("Action range:", env.action_spec.space.low, "to", env.action_spec.space.high)
```

## 3. Actor-Critic Networks

For continuous actions, the actor outputs parameters of a distribution (mean and std).

```python
# Dimensions
obs_dim = env.observation_spec["observation"].shape[-1]
act_dim = env.action_spec.shape[-1]
hidden_dim = 64

# Actor Network: outputs (mean, std) for a Normal distribution
actor_net = nn.Sequential(
    nn.Linear(obs_dim, hidden_dim),
    nn.Tanh(),
    nn.Linear(hidden_dim, hidden_dim),
    nn.Tanh(),
    nn.Linear(hidden_dim, 2 * act_dim),  # 2x for mean AND std
    NormalParamExtractor()  # Splits output into loc and scale
)

# Critic Network: outputs V(s)
critic_net = nn.Sequential(
    nn.Linear(obs_dim, hidden_dim),
    nn.Tanh(),
    nn.Linear(hidden_dim, hidden_dim),
    nn.Tanh(),
    nn.Linear(hidden_dim, 1)
)
```

## 4. TorchRL Actor and Critic Modules

```python
# Wrap actor in TensorDictModule
actor_module = TensorDictModule(
    actor_net,
    in_keys=["observation"],
    out_keys=["loc", "scale"]  # Parameters for the distribution
)

# Create probabilistic actor (samples from distribution)
actor = ProbabilisticActor(
    module=actor_module,
    in_keys=["loc", "scale"],
    out_keys=["action"],
    distribution_class=TanhNormal,  # Squashes actions to valid range
    distribution_kwargs={
        "low": env.action_spec.space.low,
        "high": env.action_spec.space.high
    },
    return_log_prob=True  # Needed for PPO loss
)

# Wrap critic
critic = ValueOperator(
    module=critic_net,
    in_keys=["observation"],
    out_keys=["state_value"]
)

# Test
test_td = env.reset()
print("Actor output:", actor(test_td))
print("Critic output:", critic(test_td))
```

## 5. Advantage Estimation (GAE)

```python
# GAE computes advantages from collected trajectories
advantage_module = GAE(
    gamma=0.99,        # Discount factor
    lmbda=0.95,        # GAE lambda
    value_network=critic,
    average_gae=True   # Normalize advantages
)
```

## 6. PPO Loss

```python
# The PPO loss module
loss_module = ClipPPOLoss(
    actor_network=actor,
    critic_network=critic,
    clip_epsilon=0.2,          # PPO clipping parameter
    entropy_coef=0.01,         # Encourage exploration
    critic_coef=0.5,           # Weight for value loss
    loss_critic_type="l2"
)

# Optimizer (both actor and critic parameters)
optimizer = Adam(loss_module.parameters(), lr=3e-4)
```

## 7. Data Collection

PPO is **on-policy**: we collect data, train on it, then discard it.

```python
collector = SyncDataCollector(
    create_env_fn=env,
    policy=actor,
    frames_per_batch=1000,   # Collect 1000 frames per iteration
    total_frames=50000,      # Total training frames
    device="cpu"
)
```

## 8. Full Training Loop

```python
print("Starting PPO Training...")

for i, batch in enumerate(collector):
    # 1. Compute advantages using GAE
    with torch.no_grad():
        advantage_module(batch)

    # 2. Flatten batch for training
    # PPO trains on individual transitions
    data = batch.reshape(-1)

    # 3. Multiple epochs over the same data (PPO trick)
    for epoch in range(4):
        # Mini-batch training
        for mb_start in range(0, len(data), 64):
            mb = data[mb_start:mb_start + 64]

            # Compute PPO loss
            loss_vals = loss_module(mb)
            loss = (
                loss_vals["loss_objective"] +    # Policy loss (clipped)
                loss_vals["loss_critic"] +       # Value loss
                loss_vals["loss_entropy"]        # Entropy bonus
            )

            # Backprop
            optimizer.zero_grad()
            loss.backward()
            torch.nn.utils.clip_grad_norm_(loss_module.parameters(), 1.0)
            optimizer.step()

    # 4. Logging
    avg_reward = batch["next", "reward"].mean().item()
    if i % 5 == 0:
        print(f"Batch {i} | Avg Reward: {avg_reward:.2f}")

print("Training complete!")
```

## 9. Custom Environments

Two approaches to create custom environments:

### Option A: Write a Gymnasium Environment (Recommended)

```python
import gymnasium as gym
from gymnasium import spaces
import numpy as np

class MyCustomEnv(gym.Env):
    def __init__(self):
        super().__init__()
        # Define spaces
        self.observation_space = spaces.Box(
            low=-np.inf, high=np.inf, shape=(4,), dtype=np.float32
        )
        self.action_space = spaces.Discrete(2)  # or spaces.Box for continuous

    def reset(self, seed=None, options=None):
        super().reset(seed=seed)
        self.state = np.zeros(4, dtype=np.float32)
        return self.state, {}  # observation, info

    def step(self, action):
        # Your environment logic here
        self.state = self.state + 0.1  # Example transition
        reward = 1.0
        terminated = False
        truncated = False
        info = {}
        return self.state, reward, terminated, truncated, info

# Use with TorchRL
env = GymEnv(MyCustomEnv)
```

### Option B: Pure TorchRL Environment

```python
from torchrl.envs import EnvBase
from torchrl.data import CompositeSpec, UnboundedContinuousTensorSpec, DiscreteTensorSpec
from tensordict import TensorDict

class MyTorchRLEnv(EnvBase):
    def __init__(self):
        super().__init__()

        # Define specs
        self.observation_spec = CompositeSpec(
            observation=UnboundedContinuousTensorSpec(shape=(4,))
        )
        self.action_spec = DiscreteTensorSpec(n=2)
        self.reward_spec = UnboundedContinuousTensorSpec(shape=(1,))

    def _reset(self, tensordict):
        return TensorDict({
            "observation": torch.zeros(4)
        }, batch_size=[])

    def _step(self, tensordict):
        action = tensordict["action"]
        # Your logic here
        return TensorDict({
            "observation": torch.randn(4),
            "reward": torch.tensor([1.0]),
            "done": torch.tensor([False]),
            "terminated": torch.tensor([False])
        }, batch_size=[])

    def _set_seed(self, seed):
        torch.manual_seed(seed)
```

## 10. Logging with TensorBoard

```python
from torch.utils.tensorboard import SummaryWriter

# Create logger
writer = SummaryWriter("runs/ppo_pendulum")

# In training loop:
for i, batch in enumerate(collector):
    # ... training code ...

    # Log metrics
    writer.add_scalar("reward/mean", batch["next", "reward"].mean(), i)
    writer.add_scalar("loss/policy", loss_vals["loss_objective"].item(), i)
    writer.add_scalar("loss/critic", loss_vals["loss_critic"].item(), i)
    writer.add_scalar("loss/entropy", loss_vals["loss_entropy"].item(), i)

writer.close()

# View with: tensorboard --logdir runs/
```

## 11. Exercises

### Exercise 1: Tune PPO
Experiment with these hyperparameters and observe the effect:
- `clip_epsilon`: Try 0.1 and 0.3
- `entropy_coef`: Try 0.0 and 0.1
- Number of epochs: Try 2 and 10

```python
# Your code here
```

### Exercise 2: CartPole with PPO
Adapt the PPO code for CartPole (discrete actions). You'll need:
- `CategoricalActor` instead of continuous
- No `TanhNormal`—use `Categorical` distribution

```python
# Your code here
```

### Exercise 3: Evaluation Script
Write a script that:
1. Loads the trained actor
2. Runs it in the environment for 10 episodes
3. Records and prints total reward per episode

```python
# Your code here
```

---

## Summary: DQN vs PPO

| Aspect | DQN | PPO |
|--------|-----|-----|
| **Action Space** | Discrete only | Discrete or Continuous |
| **Learning** | Off-policy (replay buffer) | On-policy (fresh data) |
| **Sample Efficiency** | High (reuses data) | Lower (discards data) |
| **Stability** | Can be unstable | Very stable |
| **Typical Use** | Atari games | Robotics, RLHF |
| **Networks** | Q-network + Target | Actor + Critic |

Both have their place. DQN for discrete, sample-limited tasks. PPO for continuous control and when stability matters.
