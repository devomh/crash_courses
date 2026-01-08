# Module 0: Reinforcement Learning Fundamentals

Before diving into TorchRL code, we need to understand the **concepts** behind Reinforcement Learning. This module provides the theoretical foundation that makes everything else click.

## 1. What is Reinforcement Learning?

As a data scientist, you're familiar with:
- **Supervised Learning:** Learn from labeled data (input → output pairs)
- **Unsupervised Learning:** Find patterns in unlabeled data

**Reinforcement Learning (RL)** is different:
- An **agent** learns by **interacting** with an **environment**
- It receives **rewards** (or penalties) for its actions
- The goal: learn a behavior (policy) that **maximizes cumulative reward**

### Real-World Analogy
Think of training a dog:
- The dog (agent) tries actions (sit, bark, roll over)
- You (environment) give treats (positive reward) or say "no" (negative reward)
- Over time, the dog learns which actions lead to treats

### Key Difference from Supervised Learning
| Aspect | Supervised Learning | Reinforcement Learning |
|--------|--------------------|-----------------------|
| Feedback | Correct answer provided | Only a reward signal (no "correct action") |
| Data | Fixed dataset | Generated through interaction |
| Goal | Minimize prediction error | Maximize cumulative reward |
| Decisions | Independent | Sequential (actions affect future states) |

## 2. The Agent-Environment Loop

RL follows a simple loop:

```
┌─────────────────────────────────────────────────────┐
│                                                     │
│   ┌─────────┐      action (aₜ)      ┌───────────┐  │
│   │         │ ───────────────────▶  │           │  │
│   │  Agent  │                       │Environment│  │
│   │         │ ◀─────────────────── │           │  │
│   └─────────┘   state (sₜ₊₁)        └───────────┘  │
│                 reward (rₜ₊₁)                       │
│                                                     │
└─────────────────────────────────────────────────────┘
```

At each **timestep t**:
1. Agent observes the current **state** sₜ
2. Agent selects an **action** aₜ
3. Environment transitions to a new **state** sₜ₊₁
4. Environment provides a **reward** rₜ₊₁
5. Repeat

## 3. Markov Decision Process (MDP)

RL problems are formalized as **Markov Decision Processes**. An MDP consists of:

- **S:** Set of states (all possible situations)
- **A:** Set of actions (all possible decisions)
- **P(s'|s,a):** Transition probability (chance of reaching state s' from state s after action a)
- **R(s,a,s'):** Reward function (reward for transitioning from s to s' via action a)
- **γ (gamma):** Discount factor (0 ≤ γ ≤ 1)

### The Markov Property
"The future depends only on the present, not the past."

Mathematically: P(sₜ₊₁ | sₜ, aₜ) = P(sₜ₊₁ | s₀, a₀, s₁, a₁, ..., sₜ, aₜ)

This means the current state contains all information needed to make decisions.

### Example: CartPole
In the CartPole environment:
- **State:** [cart position, cart velocity, pole angle, pole angular velocity]
- **Actions:** Push left (0) or push right (1)
- **Reward:** +1 for every timestep the pole stays upright
- **Terminal:** Episode ends when pole falls or cart moves too far

## 4. Returns and Discounting

The agent's goal is to maximize the **return** (cumulative reward):

```
Gₜ = rₜ₊₁ + γ·rₜ₊₂ + γ²·rₜ₊₃ + ... = Σₖ γᵏ · rₜ₊ₖ₊₁
```

### Why Discount? (γ < 1)

1. **Mathematical:** Ensures the sum converges for infinite episodes
2. **Practical:** A reward now is worth more than a reward later (uncertainty)
3. **Behavioral:** Encourages the agent to achieve goals faster

| γ Value | Behavior |
|---------|----------|
| γ = 0 | Myopic: only cares about immediate reward |
| γ = 0.99 | Far-sighted: values future rewards almost equally |
| γ = 1 | No discounting (only works for finite episodes) |

## 5. Policies

A **policy** (π) defines the agent's behavior—how it selects actions.

### Deterministic Policy
π(s) = a — Given state s, always take action a

### Stochastic Policy
π(a|s) = P(action = a | state = s) — Probability distribution over actions

### Example
For CartPole:
- **Bad policy:** Always push left → pole falls immediately
- **Good policy:** Push in the direction the pole is tilting → balances longer

The goal of RL is to find the **optimal policy** π* that maximizes expected return.

## 6. Value Functions

Value functions estimate "how good" a state or action is.

### State-Value Function V(s)
"Expected return starting from state s, following policy π"

```
Vπ(s) = E[Gₜ | sₜ = s, π]
```

### Action-Value Function Q(s, a)
"Expected return starting from state s, taking action a, then following policy π"

```
Qπ(s, a) = E[Gₜ | sₜ = s, aₜ = a, π]
```

### Why Q-Values Matter
If we know Q*(s, a) for the optimal policy, we can act optimally:
```
π*(s) = argmax_a Q*(s, a)
```
Just pick the action with the highest Q-value!

## 7. The Bellman Equation

The Bellman equation is the **foundation of RL algorithms**. It expresses a recursive relationship:

### For Q-Values:
```
Q(s, a) = E[r + γ · max_a' Q(s', a')]
```

In words: "The value of taking action a in state s equals the immediate reward plus the discounted value of the best action in the next state."

### Why This Matters
We can iteratively update Q-values using this equation:
```
Q(s, a) ← Q(s, a) + α · [r + γ · max_a' Q(s', a') - Q(s, a)]
                      └──────────── TD Error ────────────┘
```

Where α is the learning rate.

## 8. Q-Learning: The Classic Algorithm

Q-Learning is a foundational RL algorithm that learns Q-values from experience.

```
Algorithm: Q-Learning
─────────────────────
Initialize Q(s, a) arbitrarily
For each episode:
    Initialize state s
    While not terminal:
        Choose action a (e.g., ε-greedy)
        Take action a, observe reward r and next state s'
        Update: Q(s,a) ← Q(s,a) + α·[r + γ·max_a' Q(s',a') - Q(s,a)]
        s ← s'
```

### The Exploration-Exploitation Dilemma
- **Exploitation:** Pick the action with highest known Q-value (greedy)
- **Exploration:** Try random actions to discover better options

**ε-greedy strategy:**
- With probability ε: take a random action (explore)
- With probability 1-ε: take the best known action (exploit)

Typically, ε starts high (explore a lot) and decreases over time (exploit more as we learn).

## 9. From Tables to Neural Networks (Deep RL)

Traditional Q-Learning stores Q-values in a table:

| State | Action 0 | Action 1 |
|-------|----------|----------|
| s₁    | 2.5      | 1.8      |
| s₂    | 0.3      | 3.1      |
| ...   | ...      | ...      |

**Problem:** This doesn't scale!
- CartPole has 4 continuous values → infinite states
- Atari games have ~10^67 possible frames

**Solution: Function Approximation**

Use a neural network to approximate Q(s, a):
```
Neural Network: state → [Q(s, a₀), Q(s, a₁), ...]
```

This is **Deep Q-Network (DQN)**—what we'll implement in this course!

## 10. Key Concepts Summary

| Term | Definition |
|------|------------|
| **Agent** | The learner/decision-maker |
| **Environment** | Everything the agent interacts with |
| **State (s)** | Current situation/observation |
| **Action (a)** | Decision made by the agent |
| **Reward (r)** | Feedback signal (scalar) |
| **Policy (π)** | Strategy for selecting actions |
| **Return (G)** | Cumulative discounted reward |
| **Value Function V(s)** | Expected return from a state |
| **Q-Function Q(s,a)** | Expected return from state-action pair |
| **Bellman Equation** | Recursive relationship for value functions |
| **TD Error** | Difference between predicted and actual return |
| **ε-greedy** | Exploration strategy (random with prob ε) |

## 11. On-Policy vs Off-Policy

Two major categories of RL algorithms:

### Off-Policy (e.g., DQN)
- Can learn from **any** data, including old experiences
- Uses a **replay buffer** to store and reuse past transitions
- More sample efficient
- The policy being evaluated ≠ policy generating data

### On-Policy (e.g., PPO)
- Learns only from data generated by the **current** policy
- Discards data after each update
- More stable but less sample efficient
- The policy being evaluated = policy generating data

## 12. What's Next?

Now that you understand:
- The agent-environment interaction loop
- MDPs and the Markov property
- Policies and value functions
- The Bellman equation and Q-learning
- Why we use neural networks (Deep RL)

You're ready to implement these concepts using **TorchRL**!

In Module 1, we'll see how TorchRL represents states, actions, and rewards using `TensorDict`, and how to wrap environments.

---

## Further Reading

For deeper understanding, these resources are excellent:

1. **Sutton & Barto - Reinforcement Learning: An Introduction** (Free online)
   - The definitive RL textbook
   - http://incompleteideas.net/book/the-book-2nd.html

2. **David Silver's RL Course** (YouTube)
   - Lectures from DeepMind's lead researcher
   - Covers theory with intuitive explanations

3. **Spinning Up in Deep RL** (OpenAI)
   - Practical introduction to deep RL
   - https://spinningup.openai.com/

4. **TorchRL Documentation**
   - Official tutorials and API reference
   - https://pytorch.org/rl/
