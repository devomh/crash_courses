# Module 2: The Agent (Modules & Actors)

In Reinforcement Learning, the **Agent** is the entity that interacts with the environment. In TorchRL, agents are built using **Modules** (standard PyTorch `nn.Module`) wrapped in **Actors**.

For Deep Q-Networks (DQN), our agent needs to estimate the Q-values (quality) of each action given a state.

---

## Conceptual Background

### What is a Q-Network Learning?

From Module 0, recall that **Q(s, a)** represents the expected return (cumulative future reward) of taking action `a` in state `s`, then following the optimal policy.

In tabular Q-learning, we store Q-values in a table. But CartPole's state is 4 continuous numbers—we can't enumerate all possible states!

**Solution:** Approximate Q(s, a) with a neural network:

```
Q_θ(s, a) ≈ Q*(s, a)
```

Where θ represents the network's learnable parameters.

```
┌─────────────────────────────────────────────────────────────────┐
│                        Q-Network                                │
│                                                                 │
│   State [x, ẋ, θ, θ̇]  ──▶  Neural Net  ──▶  [Q(s,left), Q(s,right)]  │
│   (4 numbers)              (hidden layers)     (2 numbers)      │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

The network takes a state and outputs Q-values for ALL actions simultaneously.

### From Q-Values to Actions (The Policy)

Once we have Q-values, how do we pick actions?

**Greedy Policy:**
```
π(s) = argmax_a Q(s, a)
```

Simply pick the action with the highest Q-value. In code:
```python
action = q_values.argmax()  # If Q = [2.5, 1.8], action = 0
```

This is what `QValueActor` does—it wraps your Q-network and adds the argmax step.

### The Exploration-Exploitation Dilemma

Imagine you're at a restaurant:
- **Exploitation:** Order your favorite dish (known to be good)
- **Exploration:** Try something new (might be better... or worse)

In RL:
- **Exploitation:** Take the action with highest Q-value (use what we've learned)
- **Exploration:** Take random actions (discover better strategies)

**Why explore?**
Early in training, Q-values are random/wrong. If we only exploit, we might:
- Get stuck in a local optimum
- Never discover better actions
- Fail to learn about parts of the state space

### ε-Greedy: Balancing Exploration and Exploitation

The ε-greedy strategy is simple but effective:

```
With probability ε:  take a RANDOM action (explore)
With probability 1-ε: take the BEST action (exploit)
```

**Annealing Schedule:**
- Start with high ε (e.g., 1.0 = 100% random)
- Gradually decrease ε over time (e.g., to 0.01 = 1% random)
- Early training: explore a lot to gather diverse experience
- Late training: exploit learned knowledge, explore occasionally

```
ε
│
1.0 ┤████
    │    ████
    │        ████
    │            ████
0.01┤                ████████████████
    └─────────────────────────────────▶ training steps
```

---

## 1. Setup
```python
import torch
import torch.nn as nn
from tensordict.nn import TensorDictModule
from torchrl.modules import QValueActor, EGreedyModule
from torchrl.envs import GymEnv
from torchrl.envs.transforms import TransformedEnv, DoubleToFloat, ObservationNorm, Compose

# Setup Environment (same as Module 1)
base_env = GymEnv("CartPole-v1")
env = TransformedEnv(base_env, Compose(DoubleToFloat(), ObservationNorm(in_keys=["observation"])))
env.transform[1].init_stats(num_iter=100)

input_shape = env.observation_spec["observation"].shape[-1]
output_shape = env.action_spec.space.n
```

## 2. The Neural Network (The Brain)
We start with a standard PyTorch Neural Network. For CartPole, a simple Multi-Layer Perceptron (MLP) works well.

```python
class QNetwork(nn.Module):
    def __init__(self, input_dim, output_dim):
        super().__init__()
        self.net = nn.Sequential(
            nn.Linear(input_dim, 64),
            nn.ReLU(),
            nn.Linear(64, 64),
            nn.ReLU(),
            nn.Linear(64, output_dim)
        )

    def forward(self, observation):
        return self.net(observation)

net = QNetwork(input_shape, output_shape)
print(net)
```

## 3. TensorDictModule
TorchRL components communicate via `TensorDict`. We need to wrap our network in a `TensorDictModule` to tell it which keys to read (inputs) and which keys to write (outputs).

```python
# Wrap the network
# in_keys: What does the network need? ("observation")
# out_keys: What does it produce? ("action_value")
q_module = TensorDictModule(
    module=net,
    in_keys=["observation"],
    out_keys=["action_value"]
)

# Test it
fake_data = env.reset()
output = q_module(fake_data)
print("Action Values:", output["action_value"])
```

## 4. The Actor (QValueActor)
The `TensorDictModule` just computes values. It doesn't pick an action.
For DQN, we need an actor that looks at `action_value` and picks the action with the highest value (argmax).
TorchRL provides `QValueActor` for this.

```python
# The QValueActor automatically adds an argmax step
actor = QValueActor(
    module=q_module,
    spec=env.action_spec,
    in_keys=["observation"], # Reads observation -> passes to q_module -> gets action_value -> argmax -> action
)

# Test it
output = actor(fake_data)
print("Selected Action:", output["action"])
```

## 5. Exploration (E-Greedy)
During training, we can't just greedily pick the best action (exploitation); we need to explore.
The `EGreedyModule` wraps our actor. It flips a coin:
*   With probability `eps`, pick a random action.
*   Otherwise, pick the greedy action from the actor.

```python
# Wrap the actor for exploration
# anneal=True allows us to decay epsilon over time (start high, end low)
explored_actor = EGreedyModule(
    spec=env.action_spec,
    module=actor,
    eps_init=1.0,  # Start with 100% random
    eps_end=0.01,  # End with 1% random
    annealing_num_steps=1000
)

# Test exploration
print("Exploration Action:", explored_actor(fake_data)["action"])
```

## 6. Putting it together
Now we have an agent that can interact with the environment!

```python
# Reset
td = env.reset()

# Step the explored actor (updates epsilon internally if configured)
explored_actor.step() 
td = explored_actor(td)

print(f"Observation: {td['observation']}")
print(f"Chosen Action: {td['action']}")
```

## 7. Exercises

### Exercise 1: Bigger Brain
Modify the `QNetwork` to have 3 hidden layers of size 128.

```python
# Your code here
```

### Exercise 2: Safe Exploration
Create an `EGreedyModule` with a fixed epsilon of 0.5 (50% random) that does **not** anneal.

```python
# Your code here
```

### Exercise 3: Integration
Write a simple loop that runs the `explored_actor` in the `env` for 10 steps and prints the rewards.

```python
# Your code here
```
