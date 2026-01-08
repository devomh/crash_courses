# Module 4: Deep Q-Networks (DQN)

Now we have all the components:
1.  **Environment** (GymEnv + Transforms)
2.  **Agent** (QValueActor + EGreedy)
3.  **Collector** (SyncDataCollector)
4.  **Buffer** (TensorDictReplayBuffer)

It's time to build the **Loss Function** and the **Training Loop**.

---

## Conceptual Background

### The DQN Loss Function

From Module 0, recall the Bellman equation for Q-values:

```
Q*(s, a) = E[r + γ · max_a' Q*(s', a')]
```

We want our network Q_θ to approximate Q*. So we minimize the difference:

```
Loss = (Q_θ(s, a) - Target)²

where Target = r + γ · max_a' Q_θ(s', a')
```

This is just **Mean Squared Error** between our prediction and the "target" Q-value.

### The Problem: Moving Target

Here's the catch—the **target depends on our own network**:

```
Target = r + γ · max_a' Q_θ(s', a')
                       ▲
                       └── This uses the same network we're training!
```

As we update Q_θ, the target changes. It's like chasing a moving goalpost:
- Network improves → targets change → network chases new targets → targets change again...

This causes **instability and oscillation**.

### Solution: Target Networks

**Key Insight:** Use a **separate, frozen copy** of the network to compute targets.

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│   Online Network Q_θ          Target Network Q_θ⁻          │
│   (updated every step)        (updated slowly)              │
│                                                             │
│   Used for:                   Used for:                     │
│   - Selecting actions         - Computing targets           │
│   - Computing Q(s,a)          - r + γ·max Q_θ⁻(s',a')       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

The target network θ⁻ provides **stable targets** while we update the online network θ.

### Soft Update (Polyak Averaging)

How do we update the target network? Two options:

**Hard Update:** Copy weights every N steps
```
θ⁻ ← θ   (every 1000 steps)
```

**Soft Update (Polyak Averaging):** Slowly blend weights every step
```
θ⁻ ← τ·θ + (1-τ)·θ⁻   (every step, τ = 0.005)
```

Soft update is smoother and often works better. TorchRL's `SoftUpdate` uses:
```
eps = 0.995 means τ = 1 - 0.995 = 0.005
```

So the target network moves slowly toward the online network (0.5% per step).

### Double DQN (Bonus)

Standard DQN tends to **overestimate** Q-values because:
```
max_a' Q(s', a')  ← max is biased upward due to noise
```

**Double DQN** fixes this by decoupling action selection and evaluation:
```
# Standard DQN target:
Target = r + γ · Q_θ⁻(s', argmax_a' Q_θ⁻(s', a'))

# Double DQN target:
Target = r + γ · Q_θ⁻(s', argmax_a' Q_θ(s', a'))
                         ▲
                         └── Online network selects, target network evaluates
```

TorchRL's `DQNLoss` has a `double_dqn=True` option for this.

### The Complete DQN Training Loop

```
1. Collect data: env → replay buffer
2. Sample batch from buffer
3. Compute loss:
   - Predict Q(s, a) using online network
   - Compute target: r + γ·max Q_θ⁻(s', a')
   - Loss = MSE(prediction, target)
4. Backpropagate and update online network
5. Soft-update target network
6. Repeat
```

---

## 1. Setup
(Assuming previous imports and setup are done. We will consolidate them in the final script.)

```python
from torchrl.objectives import DQNLoss, SoftUpdate
from torch.optim import Adam
```

## 2. The Loss Function
In DQN, we minimize the difference between our **Current Q-Value** and the **Target Q-Value** (Reward + Discount * Max Next Q-Value).
TorchRL's `DQNLoss` handles this calculation.

```python
loss_module = DQNLoss(
    value_network=actor,          # The Q-Value actor we built
    loss_function="l2",           # Mean Squared Error
    delay_value=True              # For Target Network mechanism
)

# Create the Target Network Updater
# This slowly updates the target network parameters towards the online network
target_net_updater = SoftUpdate(loss_module, eps=0.995) # polyak averaging
```

## 3. The Optimizer
Standard PyTorch optimization.

```python
optimizer = Adam(loss_module.parameters(), lr=1e-3)
```

## 4. The Training Loop
This is where the magic happens. We iterate through the collector, train on the buffer, and update the agent.

```python
total_frames = 10000
frames_per_batch = 200
pbar = range(0, total_frames, frames_per_batch)

# 1. Initialize Collector
collector.iterator() 

for i in pbar:
    # 2. Collect Data
    for data in collector:
        # 3. Store in Buffer
        replay_buffer.extend(data.reshape(-1))
        
        # 4. Train (if we have enough data)
        if len(replay_buffer) > 1000:
            for _ in range(10): # Optimization steps per batch
                # Sample
                batch = replay_buffer.sample()
                
                # Compute Loss
                loss_vals = loss_module(batch)
                loss_value = loss_vals["loss"]
                
                # Backprop
                optimizer.zero_grad()
                loss_value.backward()
                optimizer.step()
                
                # Update Target Network
                target_net_updater.step()
        
        # Break after one collection step to update progress bar (or loop differently)
        break 
        
    print(f"Step {i} completed.")
```

## 5. Prioritized Replay Integration
If you are using PER (from Module 3), you need to feed the priorities back to the buffer.

```python
# Inside the training loop:
loss_vals = loss_module(batch)
loss_value = loss_vals["loss"]

# ... backprop ...

# Update priorities
# DQNLoss returns 'td_error' which we can use as priority
replay_buffer.update_priority(batch["index"], loss_vals["td_error"])
```

## 6. Full Working Example
Here is a consolidated, minimal working DQN script.

```python
import torch
import torch.nn as nn
from tensordict.nn import TensorDictModule
from torchrl.envs import GymEnv, TransformedEnv, Compose, DoubleToFloat, ObservationNorm, StepCounter
from torchrl.modules import QValueActor, EGreedyModule
from torchrl.collectors import SyncDataCollector
from torchrl.data import TensorDictReplayBuffer, LazyMemmapStorage
from torchrl.objectives import DQNLoss, SoftUpdate
from torch.optim import Adam

# 1. Env
base_env = GymEnv("CartPole-v1")
env = TransformedEnv(base_env, Compose(DoubleToFloat(), ObservationNorm(in_keys=["observation"]), StepCounter()))
env.transform[1].init_stats(num_iter=100)

# 2. Agent
net = nn.Sequential(nn.Linear(4, 64), nn.ReLU(), nn.Linear(64, 2))
q_module = TensorDictModule(net, in_keys=["observation"], out_keys=["action_value"])
actor = QValueActor(q_module, spec=env.action_spec)
explored_actor = EGreedyModule(spec=env.action_spec, module=actor, eps_init=1.0, eps_end=0.05, annealing_num_steps=10000)

# 3. Collector & Buffer
collector = SyncDataCollector(env, explored_actor, frames_per_batch=200, total_frames=20000, device="cpu")
buffer = TensorDictReplayBuffer(storage=LazyMemmapStorage(10000), batch_size=64)

# 4. Loss
loss_module = DQNLoss(actor, loss_function="l2", delay_value=True)
updater = SoftUpdate(loss_module, eps=0.995)
optimizer = Adam(loss_module.parameters(), lr=1e-3)

# 5. Loop
print("Starting training...")
for i, data in enumerate(collector):
    buffer.extend(data.reshape(-1))
    
    if len(buffer) > 500:
        for _ in range(5):
            batch = buffer.sample()
            loss = loss_module(batch)["loss"]
            
            optimizer.zero_grad()
            loss.backward()
            optimizer.step()
            updater.step()
            
    if i % 10 == 0:
        print(f"Batch {i} | Avg Reward: {data['next', 'reward'].mean().item():.2f}")

print("Training finished!")
```

## 7. Exercises

### Exercise 1: Hyperparameters
Try changing `frames_per_batch` to 10 and `optimization_steps` (inner loop) to 1. How does this affect training speed and stability?

### Exercise 2: Double DQN
Look at the documentation for `DQNLoss` and find the argument to enable **Double DQN**. Enable it.

### Exercise 3: Visualization
Write a script to run the trained `actor` (not `explored_actor`!) in the environment for one episode and print the total reward.

```python
# Your code here
```
