# Module 1: The Primitives (TensorDict & Envs)

TorchRL is built on a specific data carrier called **TensorDict**. Unlike other RL libraries that pass around tuples of `(observation, action, reward, next_observation, done)`, TorchRL unifies everything into a single, efficient dictionary-like structure.

In this module, we will learn how `TensorDict` works and how to interact with environments.

---

## Conceptual Background

### Connecting to RL Fundamentals

In Module 0, we learned about the **agent-environment loop**:

```
Agent observes state → Agent takes action → Environment returns (next_state, reward, done)
```

Every RL library needs to represent this data somehow. The naive approach:

```python
# Typical RL tuple - hard to manage!
state = np.array([0.1, 0.2, 0.3, 0.4])
action = 1
reward = 1.0
next_state = np.array([0.15, 0.25, 0.35, 0.45])
done = False
```

**Problems with tuples:**
- Easy to mix up order (was it `state, action, reward` or `action, state, reward`?)
- Hard to batch (need to stack each element separately)
- No type checking or shape validation
- Difficult to add metadata (priorities, indices, etc.)

### Why TensorDict?

TorchRL's `TensorDict` solves these problems by treating a **transition as a single object**:

```python
# TorchRL way - clean and unified
transition = TensorDict({
    "observation": tensor([0.1, 0.2, 0.3, 0.4]),
    "action": tensor([1]),
    "reward": tensor([1.0]),
    "next_observation": tensor([0.15, 0.25, 0.35, 0.45]),
    "done": tensor([False])
}, batch_size=[])
```

**Benefits:**
- Self-documenting (keys tell you what data is what)
- Batching is automatic (just stack TensorDicts)
- All TorchRL components speak the same "language"
- GPU transfer moves everything at once

### Environments as MDP Implementations

In Module 0, we defined an **MDP** as (S, A, P, R, γ). An RL environment is a **concrete implementation** of an MDP:

| MDP Component | Environment Implementation |
|---------------|---------------------------|
| State space S | `env.observation_spec` |
| Action space A | `env.action_spec` |
| Transition P(s'\|s,a) | `env.step()` (stochastic internally) |
| Reward R(s,a,s') | Returned by `env.step()` |
| Initial state | `env.reset()` |

When you call `env.step(action)`, you're sampling from the MDP's transition dynamics!

---

## 1. Setup
Install the necessary libraries.

```python
# Install TorchRL and dependencies
%pip install torch torchrl tensordict gymnasium[classic_control] -q

import torch
from tensordict import TensorDict
from torchrl.envs import GymEnv
from torchrl.envs.transforms import TransformedEnv, Compose, ObservationNorm, DoubleToFloat, StepCounter
```

## 2. What is TensorDict?
A `TensorDict` is a dictionary-like container for tensors. The key feature is that **all tensors share a common batch size**. This makes it incredibly easy to manage batches of data (like a batch of 32 experience steps) without worrying about individual tensor shapes.

```python
# Create a simple TensorDict with a batch size of 2
data = TensorDict({
    "observation": torch.randn(2, 4),  # Batch size 2, feature dim 4
    "action": torch.zeros(2, 1)        # Batch size 2, action dim 1
}, batch_size=[2])

print("TensorDict:", data)
print("Observation shape:", data["observation"].shape)
```

### Batching & Stacking
One of the most powerful features is `stack`. If you have individual steps, you can stack them into a batch effortlessly.

```python
d1 = TensorDict({"a": torch.randn(3)}, batch_size=[])
d2 = TensorDict({"a": torch.randn(3)}, batch_size=[])

# Stack them to create a batch of 2
batch = torch.stack([d1, d2], dim=0)
print("Stacked Batch Size:", batch.batch_size)
print("Stacked Data:
", batch)
```

## 3. Environments with GymEnv
TorchRL doesn't reinvent the wheel; it wraps standard libraries like Gymnasium. The `GymEnv` wrapper automatically converts inputs and outputs to `TensorDict`.

Let's load the classic `CartPole-v1` environment.

```python
# Create the environment
env = GymEnv("CartPole-v1")

print("Environment:", env)
```

### Specs
Instead of `env.observation_space`, TorchRL uses `specs`. This describes the expected shapes and data types for inputs (actions) and outputs (observations, rewards).

```python
print("Action Spec:", env.action_spec)
print("Reward Spec:", env.reward_spec)
print("Observation Spec:", env.observation_spec)
```

### Interacting with the Environment
In standard Gym, `env.step()` returns a tuple. In TorchRL, `env.step()` takes a `TensorDict` (containing the action) and returns a `TensorDict` (containing the next observation, reward, and done signal).

```python
# 1. Reset the environment (returns the first observation)
tensordict = env.reset()
print("Initial State:", tensordict)

# 2. Pick a random action based on the spec
action = env.action_spec.rand()
tensordict["action"] = action # Add action to the tensordict

# 3. Step the environment
tensordict = env.step(tensordict)
print("Step Result:", tensordict)
```

## 4. Transforms
Raw environment data is rarely ready for a neural network. We need to normalize, resize, or cast types. `TransformedEnv` handles this.

```python
# Create a base env
base_env = GymEnv("CartPole-v1")

# Define a pipeline of transforms
transforms = Compose(
    # Convert 64-bit float to 32-bit (standard for Neural Networks)
    DoubleToFloat(),
    # Normalize observations (computes running mean/std)
    ObservationNorm(in_keys=["observation"]),
    # Count steps to handle truncation (optional but good practice)
    StepCounter()
)

# Wrap the environment
env = TransformedEnv(base_env, transforms)

# Initialize normalization stats (run a few random steps)
env.transform[1].init_stats(num_iter=100, reduce_dim=0, cat_dim=0)

print("Transformed Environment:", env)
```

Now, when we call `env.reset()` or `env.step()`, the data is automatically normalized!

```python
td = env.reset()
print("Normalized Observation:", td["observation"])
```

## 5. Exercises

### Exercise 1: Custom TensorDict
Create a `TensorDict` with a batch size of `[5]`. It should contain:
*   `"images"`: Random tensors of shape (5, 3, 32, 32)
*   `"labels"`: Random integer tensors of shape (5,)

```python
# Your code here
```

### Exercise 2: Pendulum Wrapper
Load the `Pendulum-v1` environment using `GymEnv`. Print its `action_spec`. Is the action continuous or discrete?

```python
# Your code here
```

### Exercise 3: Scaling Rewards
Look up the `RewardScaling` transform in TorchRL documentation (or guess). Create a `TransformedEnv` for CartPole that scales the reward by a factor of 0.1.

```python
# Your code here
```

```