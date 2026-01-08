# Module 5: Parallel Execution (Scaling Up)

In RL, the bottleneck is often the environment interaction, not the GPU training. To speed this up, we run multiple environments in parallel.

TorchRL makes this trivial with `ParallelEnv`.

## 1. Setup
```python
import torch
import time
from torchrl.envs import GymEnv, ParallelEnv
from torchrl.collectors import SyncDataCollector
from torchrl.modules import QValueActor # ... imports from previous modules
```

## 2. Serial vs. Parallel
First, let's look at a serial environment (what we've used so far).

```python
def make_env():
    return GymEnv("CartPole-v1")

# Single environment
serial_env = make_env()
```

Now, let's create 4 environments running in parallel processes.

```python
# Parallel environment
# num_workers: How many processes
# create_env_fn: Function to create a SINGLE env (passed to workers)
parallel_env = ParallelEnv(
    num_workers=4,
    create_env_fn=make_env
)

print("Parallel Env:", parallel_env)
```

## 3. Interactions with ParallelEnv
`ParallelEnv` behaves exactly like a single environment, but it returns batches of data!

```python
# Reset
# Returns a TensorDict with batch_size=[4] (one for each worker)
td = parallel_env.reset()
print("Reset Batch Size:", td.batch_size) 

# Step
# We need to provide 4 actions
actions = parallel_env.action_spec.rand() # Generates [4, 1] random actions
td["action"] = actions
td = parallel_env.step(td)

print("Step Batch Size:", td.batch_size)
print("Rewards shape:", td["next", "reward"].shape)
```

## 4. Benchmarking
Let's verify if it's actually faster.

```python
def benchmark(env, steps=1000):
    env.reset()
    start = time.time()
    for _ in range(steps):
        td = env.rand_action(env.reset())
        env.step(td)
    end = time.time()
    return end - start

# Note: For very simple envs like CartPole, overhead might make Parallel slower!
# Parallelism shines with complex envs or huge batch sizes.
print("Serial Time:", benchmark(serial_env, steps=200))
print("Parallel Time:", benchmark(parallel_env, steps=50)) # 50 steps * 4 workers = 200 frames
```

## 5. Using ParallelEnv with Collector
The `SyncDataCollector` works seamlessly with `ParallelEnv`. You simply pass the parallel environment to it.

```python
# When using ParallelEnv, frames_per_batch should be a multiple of num_workers
collector = SyncDataCollector(
    create_env_fn=parallel_env,
    policy=None, # Random policy for demo
    frames_per_batch=400, # 400 frames = 100 steps per worker
    total_frames=1000
)

for batch in collector:
    print("Collected Batch:", batch.batch_size)
    # The collector flattens the [num_workers, step] dimensions by default?
    # Actually, SyncDataCollector usually returns [frames_per_batch]
    break
```

**Crucial Detail:** When `SyncDataCollector` gathers data from `ParallelEnv`, it usually stacks/concatenates the results so you get a clean batch of `frames_per_batch` size, ready for the replay buffer.

## 6. Closing
Always close parallel environments to free up system resources.

```python
parallel_env.close()
```

## 7. Exercises

### Exercise 1: Scaling Up
Create a `ParallelEnv` with 10 workers. Check the batch size of the reset state.

```python
# Your code here
```

### Exercise 2: Transforms with ParallelEnv
You can wrap `ParallelEnv` with `TransformedEnv` just like a normal one! Or, you can apply transforms inside each worker.
Try applying `ObservationNorm` to the `ParallelEnv` output (wrapping the whole thing).

```python
# Your code here
```
