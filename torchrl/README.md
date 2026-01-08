# TorchRL: Crash Course

Welcome to the **TorchRL Crash Course**. This series teaches Reinforcement Learning from the ground up using PyTorch's official RL library, TorchRL.

## Who Is This For?

Data scientists and ML practitioners who:
- Understand Python and PyTorch basics
- Want to learn Reinforcement Learning
- Need practical, working code examples

**No prior RL knowledge required!** Module 0 covers all the fundamentals.

## What You'll Learn

By the end of this course, you will:
- Understand core RL concepts (MDPs, policies, value functions, Q-learning)
- Build and train DQN agents for discrete action spaces
- Build and train PPO agents for continuous control
- Scale training with parallel environments
- Debug common RL training issues

## Technology Stack

- **Framework:** [PyTorch](https://pytorch.org/) & [TorchRL](https://pytorch.org/rl/)
- **Data Structure:** [TensorDict](https://github.com/pytorch/tensordict) (The backbone of TorchRL)
- **Environments:** [Gymnasium](https://gymnasium.farama.org/)
- **Interface:** Jupyter Notebooks (via Jupytext Markdown)

## Course Structure

### Part 1: Foundations
| Module | Topic | Description |
|--------|-------|-------------|
| [00](00_rl_fundamentals.md) | RL Fundamentals | MDPs, policies, value functions, Bellman equation, Q-learning |
| [01](01_tensordict_envs.md) | TensorDict & Envs | TorchRL's data structure and environment wrappers |
| [02](02_agents_exploration.md) | Agents & Exploration | Q-networks, actors, epsilon-greedy exploration |

### Part 2: Deep Q-Learning
| Module | Topic | Description |
|--------|-------|-------------|
| [03](03_collectors_buffers.md) | Collectors & Buffers | Data collection, replay buffers, prioritized sampling |
| [04](04_dqn_training.md) | DQN Training | Loss functions, target networks, full training loop |
| [05](05_parallel_envs.md) | Parallel Environments | Scaling with ParallelEnv for faster training |

### Part 3: Advanced Topics
| Module | Topic | Description |
|--------|-------|-------------|
| [06](06_advanced_ppo.md) | PPO & Customization | On-policy methods, actor-critic, custom environments |
| [07](07_debugging_visualization.md) | Metrics & Debugging | Experiment tracking, multi-seed analysis, statistical comparisons, W&B |

## Getting Started

### Prerequisites

```bash
pip install torch torchrl tensordict gymnasium[classic_control]
```

For visualization:
```bash
pip install matplotlib tensorboard
```

### Running the Course

These files are formatted as **Jupytext Markdown**—they work in VS Code or Jupyter Lab:

1. Open any `.md` file in Jupyter Lab, or
2. Use VS Code with the Jupyter extension
3. Run code cells interactively

### Suggested Learning Path

1. **Start with Module 0** even if you know some RL—it establishes terminology
2. Work through Modules 1-4 to build your first DQN agent
3. Try Module 5 to speed up training
4. Move to Module 6 for continuous control with PPO
5. Reference Module 7 when troubleshooting

## Key Concepts by Module

```
Module 0: MDP → Policy → Value Function → Q-Learning → Why Deep RL

Module 1: TensorDict → GymEnv → TransformedEnv

Module 2: QNetwork → QValueActor → EGreedyModule

Module 3: SyncDataCollector → ReplayBuffer → PrioritizedSampler

Module 4: DQNLoss → SoftUpdate → Training Loop

Module 5: ParallelEnv → Vectorized Collection

Module 6: ProbabilisticActor → ClipPPOLoss → GAE → Custom Envs

Module 7: RLMetricsLogger → Multi-Seed → Statistical Analysis → W&B
```

## Further Reading

### Books
- **Sutton & Barto - Reinforcement Learning: An Introduction** (Free)
  - The definitive RL textbook
  - http://incompleteideas.net/book/the-book-2nd.html

### Courses
- **David Silver's RL Course** (YouTube)
  - DeepMind's lead researcher explains theory intuitively
  - https://www.youtube.com/playlist?list=PLqYmG7hTraZDM-OYHWgPebj2MfCFzFObQ

- **Spinning Up in Deep RL** (OpenAI)
  - Practical intro with algorithm implementations
  - https://spinningup.openai.com/

### Documentation
- **TorchRL Documentation**
  - Official tutorials and API
  - https://pytorch.org/rl/

- **Gymnasium Documentation**
  - Environment details and creation
  - https://gymnasium.farama.org/

### Papers (Optional)
- [Playing Atari with Deep RL](https://arxiv.org/abs/1312.5602) - Original DQN paper
- [Proximal Policy Optimization](https://arxiv.org/abs/1707.06347) - PPO paper
- [Prioritized Experience Replay](https://arxiv.org/abs/1511.05952) - PER paper

## FAQ

**Q: Do I need a GPU?**
A: No, all examples run on CPU. GPU helps for larger networks/environments.

**Q: How long does training take?**
A: CartPole DQN: ~2-5 minutes. Pendulum PPO: ~5-10 minutes. Results vary.

**Q: What if training doesn't work?**
A: See Module 7. RL is sensitive—try different learning rates and seeds first.

**Q: Can I use this for my own project?**
A: Yes! Module 6 shows how to wrap custom environments.

## Contributing

Found an issue or have a suggestion? Open an issue or PR!

## License

MIT License - Use freely for learning and projects.
