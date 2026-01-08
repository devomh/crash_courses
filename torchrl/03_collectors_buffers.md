# Module 3: Data Collection & Storage

Training RL agents requires a lot of data. We need to:
1.  **Collect** experience (Observation, Action, Reward, Next Observation).
2.  **Store** it in a Replay Buffer.
3.  **Sample** batches for training (often prioritizing "surprising" experiences).

---

## Conceptual Background

### Why Can't We Just Train on Data Immediately?

In supervised learning, we train on a fixed, shuffled dataset. RL is different:
- Data is generated **sequentially** (s₁→s₂→s₃→...)
- Consecutive samples are **highly correlated** (s₂ looks a lot like s₁)
- The data distribution **changes** as the policy improves

Training on correlated, sequential data causes problems:
- Neural networks "forget" earlier experiences
- Gradients become noisy and unstable
- Learning oscillates or diverges

### Experience Replay: The Solution

**Key Insight:** Store past experiences and train on random samples.

```
┌─────────────────────────────────────────────────────────────┐
│                     Replay Buffer                           │
│  ┌─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┐   │
│  │ t=1 │ t=2 │ t=3 │ ... │t=100│t=101│ ... │t=999│t=1000│  │
│  └─────┴─────┴─────┴─────┴─────┴─────┴─────┴─────┴─────┘   │
│                          │                                  │
│              Random sample batch of 32                      │
│                          ▼                                  │
│         [t=42, t=891, t=7, t=503, t=234, ...]              │
└─────────────────────────────────────────────────────────────┘
```

**Benefits of Experience Replay:**
1. **Breaks correlation:** Random sampling decorrelates sequential data
2. **Sample efficiency:** Reuse experiences multiple times (not just once)
3. **Stable learning:** Smooth gradient updates from diverse experiences

This is why DQN is called **off-policy**: we learn from old data, not just the current policy's actions.

### Prioritized Experience Replay (PER)

Not all experiences are equally valuable. Some transitions are "surprising"—the agent's prediction was very wrong.

**TD Error** measures surprise:
```
TD Error = |r + γ·max Q(s',a') - Q(s,a)|
```

A high TD error means "I didn't expect this!" → valuable for learning.

**PER samples transitions proportionally to their TD error:**
- High TD error → sampled more often
- Low TD error → sampled less often

```
Priority ∝ |TD Error|^α

where α controls how much prioritization matters:
- α = 0: uniform random sampling (no prioritization)
- α = 1: fully proportional to TD error
- α = 0.6-0.7: typical values (some prioritization)
```

**Important:** After training on a sample, update its priority (TD error changes as the network improves).

### On-Policy vs Off-Policy Data Collection

| Approach | Data Usage | Buffer? | Example Algorithms |
|----------|------------|---------|-------------------|
| **Off-Policy** | Reuse old data | Yes (large) | DQN, SAC, DDPG |
| **On-Policy** | Use once, discard | No (or small) | PPO, A2C, REINFORCE |

Off-policy methods are more **sample efficient** (reuse data).
On-policy methods are often more **stable** (data matches current policy).

---

## 1. Setup
```python
import torch
from torchrl.collectors import SyncDataCollector
from torchrl.data import TensorDictReplayBuffer, LazyMemmapStorage, PrioritizedSampler
from torchrl.envs import GymEnv
from torchrl.envs.transforms import TransformedEnv, DoubleToFloat, ObservationNorm, Compose
from torchrl.modules import QValueActor, EGreedyModule, TensorDictModule
import torch.nn as nn

# --- Recreate previous components for context ---
env = TransformedEnv(GymEnv("CartPole-v1"), Compose(DoubleToFloat(), ObservationNorm(in_keys=["observation"])))
net = nn.Sequential(nn.Linear(4, 64), nn.ReLU(), nn.Linear(64, 2))
actor = QValueActor(TensorDictModule(net, in_keys=["observation"], out_keys=["action_value"]), spec=env.action_spec)
explored_actor = EGreedyModule(spec=env.action_spec, module=actor, eps_init=1.0, eps_end=0.1, annealing_num_steps=1000)
# ------------------------------------------------
```

## 2. The Collector
The `SyncDataCollector` is the engine that drives the agent through the environment. It handles the `env.reset() -> act -> step` loop automatically.

```python
collector = SyncDataCollector(
    create_env_fn=env,          # The environment
    policy=explored_actor,      # The agent
    frames_per_batch=200,       # How many frames to collect per iteration
    total_frames=1000,          # Total frames before collector stops (for training loops)
    device="cpu",
    storing_device="cpu",
)

# Collect a batch
for i, batch in enumerate(collector):
    print(f"Batch {i} shape: {batch.batch_size}")
    print(f"Average Reward: {batch['next', 'reward'].mean().item()}")
    break # Just one batch for demo
```

The `batch` is a `TensorDict` containing 200 steps stacked together!

## 3. Replay Buffer
We don't train on the data immediately and discard it (that's On-Policy). For DQN (Off-Policy), we store it.

TorchRL uses `TensorDictReplayBuffer`.
*   **Storage:** `LazyMemmapStorage` stores data on disk (mapped to memory), allowing huge buffers without crashing RAM.
*   **Sampler:** Determines how to pick data.

```python
# Create a Replay Buffer
replay_buffer = TensorDictReplayBuffer(
    storage=LazyMemmapStorage(max_size=10000), # Store up to 10k frames
    batch_size=32                              # Sample 32 frames at a time
)

# Add data to buffer
# We flatten the batch because the buffer stores individual transitions
replay_buffer.extend(batch.reshape(-1))

print("Buffer size:", len(replay_buffer))
```

## 4. Prioritized Experience Replay (PER)
Not all experiences are equal. Some are more "surprising" (high error) and valuable for learning.
PER samples these transitions more frequently.

In TorchRL, we just change the `sampler`.

```python
prioritized_buffer = TensorDictReplayBuffer(
    storage=LazyMemmapStorage(max_size=10000),
    sampler=PrioritizedSampler(max_capacity=10000, alpha=0.7, beta=0.5),
    batch_size=32
)

# Add data
prioritized_buffer.extend(batch.reshape(-1))

# Sample
sample = prioritized_buffer.sample()
print("Sampled Batch:", sample.batch_size)
print("Indices chosen:", sample["index"]) # Indices of data chosen
```

⚠️ **Note:** When using PER, you must update the priorities after calculating loss!
```python
# (In your training loop later)
# prioritized_buffer.update_priority(index, priority)
```

## 5. Exercises

### Exercise 1: Collecting More
Modify the collector to collect 500 frames per batch. Run it and verify the output batch size.

```python
# Your code here
```

### Exercise 2: Buffer Capacity
Create a Replay Buffer with a tiny capacity of 50. Extend it with 100 items. What happens? Does it crash or overwrite?

```python
# Your code here
```

### Exercise 3: Inspecting the Buffer
Sample a batch from the buffer and print the average reward of that sampled batch.

```python
# Your code here
```
