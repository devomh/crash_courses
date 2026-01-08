# TorchRL: Crash Course Syllabus

This course provides a comprehensive guide to Reinforcement Learning using PyTorch's official library, **TorchRL**. Starting from RL fundamentals, we build up to training agents with DQN and PPO.

---

## Module 0: RL Fundamentals (Theory)

**Goal:** Understand the concepts before the code.

### Topics
- What is Reinforcement Learning? (vs Supervised/Unsupervised)
- The Agent-Environment Loop
- Markov Decision Processes (MDPs): States, Actions, Rewards, Transitions
- Returns and Discounting (γ)
- Policies: Deterministic vs Stochastic
- Value Functions: V(s) and Q(s,a)
- The Bellman Equation
- Q-Learning Algorithm
- Exploration vs Exploitation
- From Tables to Neural Networks (Why Deep RL)
- On-Policy vs Off-Policy

### Key Equations
```
Return:     G_t = Σ γ^k · r_{t+k+1}
Bellman:    Q(s,a) = E[r + γ · max Q(s',a')]
TD Update:  Q(s,a) ← Q(s,a) + α·[r + γ·max Q(s',a') - Q(s,a)]
```

---

## Module 1: The Primitives (TensorDict & Envs)

**Goal:** Learn TorchRL's data structures and environment interface.

### Topics
- Why TensorDict? (vs tuples of tensors)
- Creating and manipulating TensorDicts
- Batching and stacking
- Environments with `GymEnv`
- Specs: action_spec, observation_spec, reward_spec
- Transforms: `TransformedEnv`, `ObservationNorm`, `DoubleToFloat`

### Concepts Introduced
- `TensorDict` as the lingua franca of TorchRL
- Environment as MDP implementation

---

## Module 2: The Agent (Modules & Actors)

**Goal:** Build neural network-based agents.

### Topics
- Q-Networks: Approximating Q(s,a) with neural networks
- `TensorDictModule`: Wrapping PyTorch modules
- `QValueActor`: From Q-values to actions (argmax)
- Exploration strategies: ε-greedy
- `EGreedyModule`: Balancing exploration and exploitation
- Annealing schedules

### Concepts Introduced
- Function approximation
- The exploration-exploitation dilemma
- Greedy policy derivation

---

## Module 3: Data Collection & Storage

**Goal:** Efficiently gather and store experience.

### Topics
- `SyncDataCollector`: Automating the env-agent loop
- Replay Buffers: `TensorDictReplayBuffer`
- Storage options: `LazyMemmapStorage` for large buffers
- Sampling strategies: Random vs Prioritized
- Prioritized Experience Replay (PER)
- TD Error as priority

### Concepts Introduced
- Why experience replay? (breaking correlation, sample efficiency)
- Off-policy learning

---

## Module 4: Deep Q-Networks (DQN)

**Goal:** Implement and train a complete DQN agent.

### Topics
- The DQN loss function
- Target networks: Stabilizing training
- Soft updates (Polyak averaging)
- Double DQN (reducing overestimation)
- Complete training loop
- Hyperparameters: learning rate, γ, batch size

### Concepts Introduced
- Moving target problem
- Why target networks help
- The DQN algorithm end-to-end

---

## Module 5: Parallel Execution (Scaling Up)

**Goal:** Speed up training with vectorized environments.

### Topics
- `ParallelEnv`: Multiple environments in parallel processes
- Serial vs Parallel benchmarking
- Integrating with `SyncDataCollector`
- Resource management and cleanup

### Concepts Introduced
- Environment as the bottleneck
- Linear scaling with workers

---

## Module 6: Advanced Topics (PPO & Customization)

**Goal:** Master on-policy methods and extend to custom problems.

### Topics
- DQN limitations (discrete actions only)
- Policy Gradient methods
- PPO: Proximal Policy Optimization
  - Clipped objective
  - Actor-Critic architecture
  - Generalized Advantage Estimation (GAE)
- `ProbabilisticActor` for continuous actions
- `ClipPPOLoss` and training loop
- Custom environments (Gymnasium and TorchRL native)
- Logging with TensorBoard

### Concepts Introduced
- Policy gradients and the policy gradient theorem
- Why clipping helps stability
- Advantage functions

---

## Module 7: Debugging, Metrics & Visualization

**Goal:** Comprehensive experiment tracking, analysis, and troubleshooting.

### Topics
- Common problems and solutions
  - Reward not increasing
  - Training diverging
  - Agent getting stuck
  - Memory issues
- **Comprehensive Metrics Collection**
  - `RLMetricsLogger` class for structured logging
  - Per-step vs per-episode metrics
  - Gradient norms, entropy, explained variance
  - Export to pandas DataFrames
- **Multi-Seed Experiments**
  - Running experiments across seeds
  - Aggregating results with confidence intervals
  - Statistical comparison (t-tests, Cohen's d)
  - Sample efficiency analysis
- **Visualization**
  - Publication-quality learning curves
  - Multi-seed plots with 95% CI
  - Algorithm comparison charts
  - Training dashboards
  - Q-value analysis
- **Experiment Tracking**
  - TensorBoard integration
  - Weights & Biases (wandb)
  - Hyperparameter sweeps
- Debugging checklist
- When to stop training

### Concepts Introduced
- RL training is empirical and sensitive
- Reproducibility through multi-seed evaluation
- Statistical rigor in RL experiments

---

## Learning Outcomes

By completing this course, you will be able to:

1. **Explain** core RL concepts (MDP, policy, value function, Bellman equation)
2. **Implement** DQN from scratch using TorchRL components
3. **Implement** PPO for continuous control tasks
4. **Debug** common RL training issues
5. **Scale** training using parallel environments
6. **Visualize** training progress with TensorBoard
7. **Extend** to custom environments

---

## Prerequisites

- Python proficiency
- PyTorch basics (tensors, nn.Module, autograd)
- Basic linear algebra (vectors, matrices)
- No prior RL knowledge required

---

## Estimated Time

| Module | Estimated Time |
|--------|---------------|
| Module 0 | 30-45 min (reading) |
| Module 1 | 30 min |
| Module 2 | 30 min |
| Module 3 | 30 min |
| Module 4 | 45 min |
| Module 5 | 20 min |
| Module 6 | 45 min |
| Module 7 | 30 min (reference) |
| **Total** | **~4-5 hours** |

---

## Assessment

Each module includes hands-on exercises. Test your understanding by:
1. Completing all exercises
2. Training DQN on CartPole to score 475+
3. Training PPO on Pendulum
4. Creating a custom environment and training an agent on it
