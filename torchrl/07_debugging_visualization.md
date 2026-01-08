# Module 7: Debugging & Visualization

Training RL agents is notoriously tricky. This module covers common issues, debugging strategies, and how to visualize training progress.

---

## 1. Common Problems and Solutions

### Problem: Reward Not Increasing

**Symptoms:** Loss decreases but agent doesn't improve

**Potential Causes & Solutions:**

| Cause | Solution |
|-------|----------|
| Learning rate too high | Reduce LR (try 1e-4 or 3e-4) |
| Learning rate too low | Increase LR (try 1e-3) |
| Not enough exploration | Increase ε or entropy coefficient |
| Too much exploration | Decrease ε faster |
| Network too small | Add more layers/units |
| Network too large | Reduce complexity (overfitting) |
| Wrong discount factor | Try γ = 0.99 (standard) |
| Bug in reward function | Print rewards, verify they make sense |

### Problem: Training Diverges / Loss Explodes

**Symptoms:** Loss becomes NaN or huge values

**Solutions:**
```python
# 1. Gradient clipping (essential!)
torch.nn.utils.clip_grad_norm_(model.parameters(), max_norm=1.0)

# 2. Lower learning rate
optimizer = Adam(model.parameters(), lr=1e-4)  # Not 1e-3

# 3. Check for NaN in data
if torch.isnan(batch["observation"]).any():
    print("NaN in observations!")

# 4. Initialize weights properly
def init_weights(m):
    if isinstance(m, nn.Linear):
        nn.init.orthogonal_(m.weight, gain=0.01)
        nn.init.zeros_(m.bias)
model.apply(init_weights)
```

### Problem: Agent Gets Stuck

**Symptoms:** Same reward forever, agent repeats same actions

**Solutions:**
```python
# 1. Check exploration is working
print(f"Current epsilon: {explored_actor.eps}")
# Should start high and decrease

# 2. Verify buffer diversity
samples = replay_buffer.sample()
print(f"Unique states: {len(torch.unique(samples['observation'], dim=0))}")
# Should be diverse, not all the same

# 3. Reset environment properly
# Make sure episodes actually terminate
print(f"Done flags: {batch['done'].sum()}")
```

### Problem: Memory Issues (OOM)

**Solutions:**
```python
# 1. Use LazyMemmapStorage (disk-backed buffer)
from torchrl.data import LazyMemmapStorage
buffer = TensorDictReplayBuffer(
    storage=LazyMemmapStorage(max_size=100000)
)

# 2. Reduce batch sizes
frames_per_batch = 100  # Not 1000
batch_size = 32  # Not 256

# 3. Clear cache periodically
torch.cuda.empty_cache()

# 4. Use smaller networks
```

---

## 2. Comprehensive Metrics Collection

As a data scientist, you need rigorous metrics to analyze training runs, compare experiments, and diagnose issues.

### 2.1 The Metrics Logger Class

A structured approach to collecting and exporting metrics:

```python
import pandas as pd
import numpy as np
from collections import defaultdict
from datetime import datetime
import json
import os

class RLMetricsLogger:
    """Comprehensive metrics collection for RL experiments."""

    def __init__(self, experiment_name: str, config: dict = None, log_dir: str = "experiments"):
        self.experiment_name = experiment_name
        self.run_id = datetime.now().strftime("%Y%m%d_%H%M%S")
        self.log_dir = os.path.join(log_dir, experiment_name, self.run_id)
        os.makedirs(self.log_dir, exist_ok=True)

        # Store config for reproducibility
        self.config = config or {}
        self._save_config()

        # Metrics storage
        self.step_metrics = defaultdict(list)      # Per-step metrics
        self.episode_metrics = defaultdict(list)   # Per-episode metrics
        self.current_step = 0
        self.current_episode = 0

        # Episode tracking
        self._episode_reward = 0
        self._episode_length = 0
        self._episode_start_step = 0

    def _save_config(self):
        with open(os.path.join(self.log_dir, "config.json"), "w") as f:
            json.dump(self.config, f, indent=2, default=str)

    def log_step(self, **metrics):
        """Log per-step metrics (called every training step)."""
        self.step_metrics["step"].append(self.current_step)
        for key, value in metrics.items():
            if isinstance(value, torch.Tensor):
                value = value.detach().cpu().item()
            self.step_metrics[key].append(value)
        self.current_step += 1

    def log_transition(self, reward: float, done: bool):
        """Track episode progress from environment transitions."""
        self._episode_reward += reward
        self._episode_length += 1

        if done:
            self.log_episode(
                reward=self._episode_reward,
                length=self._episode_length,
                steps=self.current_step - self._episode_start_step
            )
            self._episode_reward = 0
            self._episode_length = 0
            self._episode_start_step = self.current_step

    def log_episode(self, **metrics):
        """Log per-episode metrics."""
        self.episode_metrics["episode"].append(self.current_episode)
        self.episode_metrics["step"].append(self.current_step)
        for key, value in metrics.items():
            self.episode_metrics[key].append(value)
        self.current_episode += 1

    def get_step_df(self) -> pd.DataFrame:
        """Get step metrics as DataFrame."""
        return pd.DataFrame(self.step_metrics)

    def get_episode_df(self) -> pd.DataFrame:
        """Get episode metrics as DataFrame."""
        return pd.DataFrame(self.episode_metrics)

    def save(self):
        """Save all metrics to disk."""
        self.get_step_df().to_csv(os.path.join(self.log_dir, "step_metrics.csv"), index=False)
        self.get_episode_df().to_csv(os.path.join(self.log_dir, "episode_metrics.csv"), index=False)
        print(f"Metrics saved to {self.log_dir}")

    def summary(self, last_n_episodes: int = 100) -> dict:
        """Get summary statistics."""
        df = self.get_episode_df()
        if len(df) == 0:
            return {}

        recent = df.tail(last_n_episodes)
        return {
            "total_episodes": len(df),
            "total_steps": self.current_step,
            "reward_mean": recent["reward"].mean(),
            "reward_std": recent["reward"].std(),
            "reward_min": recent["reward"].min(),
            "reward_max": recent["reward"].max(),
            "reward_median": recent["reward"].median(),
            "length_mean": recent["length"].mean(),
            "success_rate": (recent["reward"] > 0).mean() if "reward" in recent else None,
        }
```

### 2.2 Essential Metrics to Track

**Per-Step Metrics:**
```python
# In your training loop:
logger.log_step(
    # Loss metrics
    loss_total=loss.item(),
    loss_policy=loss_vals.get("loss_objective", 0),
    loss_value=loss_vals.get("loss_critic", 0),
    loss_entropy=loss_vals.get("loss_entropy", 0),
    td_error=loss_vals.get("td_error", torch.tensor(0)).mean().item(),

    # Gradient metrics
    grad_norm=compute_grad_norm(model),
    grad_max=compute_grad_max(model),

    # Exploration metrics
    epsilon=getattr(explored_actor, 'eps', 0),
    entropy=compute_policy_entropy(actor, batch),

    # Value estimates (for actor-critic)
    value_mean=batch.get("state_value", torch.tensor(0)).mean().item(),
    advantage_mean=batch.get("advantage", torch.tensor(0)).mean().item(),

    # Buffer metrics
    buffer_size=len(replay_buffer),

    # Learning rate (if using scheduler)
    learning_rate=optimizer.param_groups[0]["lr"],
)
```

**Per-Episode Metrics:**
```python
# Automatically tracked via log_transition(), or manually:
logger.log_episode(
    reward=episode_total_reward,
    length=episode_steps,
    success=episode_total_reward >= threshold,  # Task-specific

    # Optional: detailed episode stats
    reward_per_step=episode_total_reward / episode_steps,
    max_q_value=max_q_seen,
    action_entropy=episode_action_entropy,
)
```

### 2.3 Utility Functions for Metrics

```python
def compute_grad_norm(model) -> float:
    """L2 norm of all gradients."""
    total_norm = 0.0
    for p in model.parameters():
        if p.grad is not None:
            total_norm += p.grad.data.norm(2).item() ** 2
    return total_norm ** 0.5

def compute_grad_max(model) -> float:
    """Maximum absolute gradient value."""
    max_grad = 0.0
    for p in model.parameters():
        if p.grad is not None:
            max_grad = max(max_grad, p.grad.data.abs().max().item())
    return max_grad

def compute_policy_entropy(actor, batch) -> float:
    """Entropy of the policy distribution (for stochastic policies)."""
    if hasattr(actor, 'get_dist'):
        with torch.no_grad():
            dist = actor.get_dist(batch)
            return dist.entropy().mean().item()
    return 0.0

def compute_explained_variance(y_pred, y_true) -> float:
    """How well the value function predicts returns."""
    var_y = np.var(y_true)
    if var_y == 0:
        return 0.0
    return 1 - np.var(y_true - y_pred) / var_y

def action_distribution(actions, num_actions: int) -> dict:
    """Compute action frequency distribution."""
    counts = np.bincount(actions.flatten(), minlength=num_actions)
    return {f"action_{i}_freq": c / len(actions) for i, c in enumerate(counts)}
```

### 2.4 Multi-Seed Experiments

For statistically valid results, always run multiple seeds:

```python
def run_experiment(config: dict, seed: int) -> pd.DataFrame:
    """Run a single experiment with given seed."""
    # Set all random seeds
    torch.manual_seed(seed)
    np.random.seed(seed)

    logger = RLMetricsLogger(
        experiment_name=config["name"],
        config={**config, "seed": seed}
    )

    # ... training loop ...

    logger.save()
    return logger.get_episode_df()

def run_multi_seed(config: dict, seeds: list = [42, 123, 456, 789, 1000]) -> pd.DataFrame:
    """Run experiment across multiple seeds."""
    all_results = []

    for seed in seeds:
        print(f"Running seed {seed}...")
        df = run_experiment(config, seed)
        df["seed"] = seed
        all_results.append(df)

    combined = pd.concat(all_results, ignore_index=True)
    return combined

# Aggregate across seeds
def aggregate_across_seeds(df: pd.DataFrame, metric: str = "reward") -> pd.DataFrame:
    """Compute mean and CI across seeds at each episode."""
    grouped = df.groupby("episode")[metric].agg(["mean", "std", "count"])
    grouped["sem"] = grouped["std"] / np.sqrt(grouped["count"])
    grouped["ci_95"] = 1.96 * grouped["sem"]
    return grouped
```

### 2.5 Statistical Analysis

```python
from scipy import stats

def compare_algorithms(results_a: pd.DataFrame, results_b: pd.DataFrame,
                       metric: str = "reward") -> dict:
    """Statistical comparison of two algorithms."""
    a_final = results_a.groupby("seed")[metric].last()
    b_final = results_b.groupby("seed")[metric].last()

    # Welch's t-test (doesn't assume equal variance)
    t_stat, p_value = stats.ttest_ind(a_final, b_final, equal_var=False)

    # Effect size (Cohen's d)
    pooled_std = np.sqrt((a_final.std()**2 + b_final.std()**2) / 2)
    cohens_d = (a_final.mean() - b_final.mean()) / pooled_std

    return {
        "a_mean": a_final.mean(),
        "a_std": a_final.std(),
        "b_mean": b_final.mean(),
        "b_std": b_final.std(),
        "t_statistic": t_stat,
        "p_value": p_value,
        "cohens_d": cohens_d,
        "significant": p_value < 0.05,
    }

def compute_sample_efficiency(df: pd.DataFrame, threshold: float) -> int:
    """Steps to reach threshold performance."""
    above_threshold = df[df["reward"] >= threshold]
    if len(above_threshold) == 0:
        return np.inf
    return above_threshold["step"].min()
```

### 2.6 Weights & Biases Integration

For serious experiment tracking, use [Weights & Biases](https://wandb.ai):

```python
# pip install wandb
import wandb

def train_with_wandb(config: dict):
    # Initialize W&B run
    wandb.init(
        project="torchrl-experiments",
        name=config.get("run_name", None),
        config=config,
        tags=config.get("tags", []),
    )

    # Training loop
    for step, data in enumerate(collector):
        # ... training ...

        # Log to W&B
        wandb.log({
            "reward/mean": avg_reward,
            "reward/episode": episode_reward,
            "loss/total": loss.item(),
            "loss/td_error": td_error,
            "exploration/epsilon": eps,
            "gradients/norm": grad_norm,
            "buffer/size": len(buffer),
        }, step=step)

        # Log histograms periodically
        if step % 100 == 0:
            wandb.log({
                "q_values": wandb.Histogram(q_values.numpy()),
                "actions": wandb.Histogram(actions.numpy()),
            }, step=step)

    # Log final model
    wandb.save("model.pt")
    wandb.finish()
```

**W&B Sweep for Hyperparameter Tuning:**
```yaml
# sweep.yaml
program: train.py
method: bayes
metric:
  name: reward/mean
  goal: maximize
parameters:
  learning_rate:
    distribution: log_uniform_values
    min: 1e-5
    max: 1e-2
  gamma:
    values: [0.95, 0.99, 0.995]
  batch_size:
    values: [32, 64, 128]
  hidden_dim:
    values: [64, 128, 256]
```

```bash
wandb sweep sweep.yaml
wandb agent <sweep_id>
```

---

## 3. Visualization with Matplotlib

### 3.1 Publication-Quality Learning Curves

```python
import matplotlib.pyplot as plt
import numpy as np

def plot_learning_curve(df: pd.DataFrame, metric: str = "reward",
                        window: int = 10, figsize=(10, 6)):
    """Plot learning curve with smoothing and raw data."""
    fig, ax = plt.subplots(figsize=figsize)

    values = df[metric].values

    # Raw data (transparent)
    ax.plot(values, alpha=0.3, color='blue', label='Raw')

    # Smoothed (moving average)
    smoothed = pd.Series(values).rolling(window=window, min_periods=1).mean()
    ax.plot(smoothed, color='blue', linewidth=2, label=f'Smoothed (window={window})')

    ax.set_xlabel("Episode", fontsize=12)
    ax.set_ylabel(metric.capitalize(), fontsize=12)
    ax.set_title(f"Training Progress: {metric.capitalize()}", fontsize=14)
    ax.legend()
    ax.grid(True, alpha=0.3)

    return fig, ax
```

### 3.2 Multi-Seed Plots with Confidence Intervals

This is the standard for RL papers—shows variance across random seeds:

```python
def plot_with_confidence_interval(df: pd.DataFrame, x: str = "episode",
                                   y: str = "reward", hue: str = "seed",
                                   window: int = 10, figsize=(10, 6)):
    """Plot mean with 95% CI shaded region across seeds."""
    fig, ax = plt.subplots(figsize=figsize)

    # Smooth each seed's data
    smoothed_data = []
    for seed in df[hue].unique():
        seed_data = df[df[hue] == seed].copy()
        seed_data[f"{y}_smooth"] = seed_data[y].rolling(window=window, min_periods=1).mean()
        smoothed_data.append(seed_data)

    smoothed_df = pd.concat(smoothed_data)

    # Aggregate across seeds
    grouped = smoothed_df.groupby(x)[f"{y}_smooth"].agg(["mean", "std", "count"])
    grouped["sem"] = grouped["std"] / np.sqrt(grouped["count"])
    grouped["ci_95"] = 1.96 * grouped["sem"]

    # Plot mean line
    ax.plot(grouped.index, grouped["mean"], color='blue', linewidth=2)

    # Plot confidence interval
    ax.fill_between(
        grouped.index,
        grouped["mean"] - grouped["ci_95"],
        grouped["mean"] + grouped["ci_95"],
        alpha=0.3,
        color='blue',
        label='95% CI'
    )

    ax.set_xlabel(x.capitalize(), fontsize=12)
    ax.set_ylabel(y.capitalize(), fontsize=12)
    ax.set_title(f"{y.capitalize()} Across {grouped['count'].iloc[0]} Seeds", fontsize=14)
    ax.legend()
    ax.grid(True, alpha=0.3)

    return fig, ax
```

### 3.3 Comparing Multiple Algorithms

```python
def plot_algorithm_comparison(results: dict, metric: str = "reward",
                               window: int = 10, figsize=(12, 6)):
    """
    Compare multiple algorithms with CI.

    Args:
        results: {"DQN": df1, "Double DQN": df2, "PPO": df3, ...}
    """
    fig, ax = plt.subplots(figsize=figsize)
    colors = plt.cm.tab10(np.linspace(0, 1, len(results)))

    for (name, df), color in zip(results.items(), colors):
        # Smooth per seed
        smoothed_data = []
        for seed in df["seed"].unique():
            seed_data = df[df["seed"] == seed].copy()
            seed_data[f"{metric}_smooth"] = seed_data[metric].rolling(
                window=window, min_periods=1
            ).mean()
            smoothed_data.append(seed_data)

        smoothed_df = pd.concat(smoothed_data)

        # Aggregate
        grouped = smoothed_df.groupby("episode")[f"{metric}_smooth"].agg(["mean", "std", "count"])
        grouped["sem"] = grouped["std"] / np.sqrt(grouped["count"])
        grouped["ci_95"] = 1.96 * grouped["sem"]

        # Plot
        ax.plot(grouped.index, grouped["mean"], color=color, linewidth=2, label=name)
        ax.fill_between(
            grouped.index,
            grouped["mean"] - grouped["ci_95"],
            grouped["mean"] + grouped["ci_95"],
            alpha=0.2,
            color=color
        )

    ax.set_xlabel("Episode", fontsize=12)
    ax.set_ylabel(metric.capitalize(), fontsize=12)
    ax.set_title("Algorithm Comparison", fontsize=14)
    ax.legend(loc='lower right')
    ax.grid(True, alpha=0.3)

    return fig, ax
```

### 3.4 Training Dashboard (Multi-Panel)

```python
def plot_training_dashboard(step_df: pd.DataFrame, episode_df: pd.DataFrame,
                            figsize=(15, 10)):
    """Comprehensive training dashboard."""
    fig, axes = plt.subplots(2, 3, figsize=figsize)

    # 1. Episode Reward
    ax = axes[0, 0]
    ax.plot(episode_df["episode"], episode_df["reward"], alpha=0.3)
    ax.plot(episode_df["episode"],
            episode_df["reward"].rolling(20, min_periods=1).mean(),
            'r-', linewidth=2)
    ax.set_xlabel("Episode")
    ax.set_ylabel("Reward")
    ax.set_title("Episode Reward")
    ax.grid(True, alpha=0.3)

    # 2. Episode Length
    ax = axes[0, 1]
    ax.plot(episode_df["episode"], episode_df["length"])
    ax.set_xlabel("Episode")
    ax.set_ylabel("Steps")
    ax.set_title("Episode Length")
    ax.grid(True, alpha=0.3)

    # 3. Loss over time
    ax = axes[0, 2]
    if "loss_total" in step_df.columns:
        ax.plot(step_df["step"], step_df["loss_total"], alpha=0.5)
        ax.set_xlabel("Step")
        ax.set_ylabel("Loss")
        ax.set_title("Training Loss")
        ax.set_yscale("log")  # Often helps visualization
    ax.grid(True, alpha=0.3)

    # 4. Gradient Norm
    ax = axes[1, 0]
    if "grad_norm" in step_df.columns:
        ax.plot(step_df["step"], step_df["grad_norm"], alpha=0.5)
        ax.set_xlabel("Step")
        ax.set_ylabel("Gradient Norm")
        ax.set_title("Gradient Norm")
    ax.grid(True, alpha=0.3)

    # 5. Exploration (epsilon or entropy)
    ax = axes[1, 1]
    if "epsilon" in step_df.columns:
        ax.plot(step_df["step"], step_df["epsilon"])
        ax.set_xlabel("Step")
        ax.set_ylabel("Epsilon")
        ax.set_title("Exploration (ε)")
    elif "entropy" in step_df.columns:
        ax.plot(step_df["step"], step_df["entropy"])
        ax.set_xlabel("Step")
        ax.set_ylabel("Entropy")
        ax.set_title("Policy Entropy")
    ax.grid(True, alpha=0.3)

    # 6. Reward Distribution (histogram)
    ax = axes[1, 2]
    ax.hist(episode_df["reward"], bins=30, edgecolor='black', alpha=0.7)
    ax.axvline(episode_df["reward"].mean(), color='r', linestyle='--',
               label=f'Mean: {episode_df["reward"].mean():.1f}')
    ax.set_xlabel("Episode Reward")
    ax.set_ylabel("Count")
    ax.set_title("Reward Distribution")
    ax.legend()
    ax.grid(True, alpha=0.3)

    plt.tight_layout()
    return fig, axes
```

### 3.5 Sample Efficiency Comparison

```python
def plot_sample_efficiency(results: dict, thresholds: list,
                            figsize=(10, 6)):
    """
    Bar chart showing steps to reach various thresholds.

    Args:
        results: {"DQN": df, "PPO": df, ...}
        thresholds: [100, 200, 400] - reward thresholds
    """
    fig, ax = plt.subplots(figsize=figsize)

    x = np.arange(len(thresholds))
    width = 0.8 / len(results)

    for i, (name, df) in enumerate(results.items()):
        steps_to_threshold = []
        for thresh in thresholds:
            steps = compute_sample_efficiency(df, thresh)
            steps_to_threshold.append(steps if steps != np.inf else df["step"].max())

        ax.bar(x + i * width, steps_to_threshold, width, label=name)

    ax.set_xlabel("Reward Threshold")
    ax.set_ylabel("Steps to Reach Threshold")
    ax.set_title("Sample Efficiency Comparison")
    ax.set_xticks(x + width * (len(results) - 1) / 2)
    ax.set_xticklabels([str(t) for t in thresholds])
    ax.legend()
    ax.grid(True, alpha=0.3, axis='y')

    return fig, ax
```

### 3.6 Q-Value Analysis (DQN)

```python
def plot_q_value_analysis(actor, env, num_episodes: int = 5):
    """Comprehensive Q-value visualization."""
    fig, axes = plt.subplots(2, 2, figsize=(12, 10))

    all_q_values = []
    all_chosen_q = []
    all_max_q = []

    for ep in range(num_episodes):
        td = env.reset()
        episode_q = []

        while True:
            with torch.no_grad():
                output = actor(td)
            q_vals = output["action_value"].numpy().flatten()
            episode_q.append(q_vals)
            all_q_values.append(q_vals)
            all_chosen_q.append(q_vals[output["action"].item()])
            all_max_q.append(q_vals.max())

            td = env.step(td)
            if td["next", "done"]:
                break
            td = td["next"]

    all_q_values = np.array(all_q_values)

    # 1. Q-values over time (last episode)
    ax = axes[0, 0]
    for i in range(all_q_values.shape[1]):
        ax.plot(all_q_values[-100:, i], label=f'Action {i}', alpha=0.7)
    ax.set_xlabel("Step")
    ax.set_ylabel("Q-Value")
    ax.set_title("Q-Values (Last 100 Steps)")
    ax.legend()
    ax.grid(True, alpha=0.3)

    # 2. Q-value distribution per action
    ax = axes[0, 1]
    ax.boxplot([all_q_values[:, i] for i in range(all_q_values.shape[1])],
               labels=[f'Action {i}' for i in range(all_q_values.shape[1])])
    ax.set_ylabel("Q-Value")
    ax.set_title("Q-Value Distribution by Action")
    ax.grid(True, alpha=0.3)

    # 3. Max Q-value trend
    ax = axes[1, 0]
    ax.plot(all_max_q, alpha=0.5)
    ax.plot(pd.Series(all_max_q).rolling(50).mean(), 'r-', linewidth=2)
    ax.set_xlabel("Step")
    ax.set_ylabel("Max Q-Value")
    ax.set_title("Max Q-Value Over Time")
    ax.grid(True, alpha=0.3)

    # 4. Q-value histogram
    ax = axes[1, 1]
    ax.hist(all_q_values.flatten(), bins=50, edgecolor='black', alpha=0.7)
    ax.set_xlabel("Q-Value")
    ax.set_ylabel("Frequency")
    ax.set_title("Q-Value Distribution")
    ax.grid(True, alpha=0.3)

    plt.tight_layout()
    return fig, axes
```

---

## 4. TensorBoard Integration

### Basic Setup

```python
from torch.utils.tensorboard import SummaryWriter

writer = SummaryWriter(f"runs/{experiment_name}")

# In training loop:
for step, data in enumerate(collector):
    # ... training ...

    # Log scalars
    writer.add_scalar("reward/mean", avg_reward, step)
    writer.add_scalar("loss/total", loss.item(), step)
    writer.add_scalar("exploration/epsilon", eps, step)

    # Log histograms (every N steps to save space)
    if step % 100 == 0:
        writer.add_histogram("q_values", output["action_value"], step)
        writer.add_histogram("actions", data["action"], step)

        # Log gradients
        for name, param in model.named_parameters():
            if param.grad is not None:
                writer.add_histogram(f"gradients/{name}", param.grad, step)

writer.close()
```

### Launch TensorBoard

```bash
tensorboard --logdir runs/
# Open http://localhost:6006 in browser
```

### Log Environment Renderings

```python
# Record video of agent playing
from torchrl.record import VideoRecorder
from torchrl.envs import TransformedEnv

# Wrap environment with recorder
record_env = TransformedEnv(
    GymEnv("CartPole-v1", render_mode="rgb_array"),
    VideoRecorder(logger=writer, tag="video", in_keys=["pixels"])
)

# Run episode
td = record_env.reset()
while not td["done"]:
    td = actor(td)
    td = record_env.step(td)
record_env.dump()  # Save video
```

---

## 5. Debugging Checklist

Before asking for help, verify:

### Environment
- [ ] `env.reset()` returns valid observation
- [ ] `env.step()` returns valid (obs, reward, done, info)
- [ ] Reward signal makes sense (not all zeros, not constant)
- [ ] Episodes actually terminate
- [ ] Action space matches your actor output

### Data Flow
- [ ] Observations are normalized (roughly mean 0, std 1)
- [ ] Actions are in valid range
- [ ] No NaN values in batch
- [ ] Buffer is being filled (`len(buffer) > 0`)
- [ ] Batch size is reasonable

### Training
- [ ] Loss is decreasing (at least initially)
- [ ] Gradients are not zero and not exploding
- [ ] Target network is being updated
- [ ] Exploration is decreasing over time

### Code
- [ ] Using `.detach()` where needed (target computation)
- [ ] Calling `optimizer.zero_grad()` before backward
- [ ] Calling `optimizer.step()` after backward
- [ ] Not training on terminal states incorrectly

---

## 6. Useful Debug Snippets

### Print TensorDict Contents

```python
def inspect_tensordict(td, prefix=""):
    """Recursively print TensorDict structure"""
    for key, value in td.items():
        if hasattr(value, 'items'):
            print(f"{prefix}{key}:")
            inspect_tensordict(value, prefix + "  ")
        else:
            print(f"{prefix}{key}: shape={value.shape}, dtype={value.dtype}")
            print(f"{prefix}  min={value.min():.3f}, max={value.max():.3f}, mean={value.mean():.3f}")

inspect_tensordict(batch)
```

### Verify Environment Dynamics

```python
def test_environment(env, num_steps=100):
    """Quick sanity check for environment"""
    td = env.reset()
    rewards = []
    dones = []

    for _ in range(num_steps):
        td["action"] = env.action_spec.rand()
        td = env.step(td)
        rewards.append(td["next", "reward"].item())
        dones.append(td["next", "done"].item())

        if td["next", "done"]:
            td = env.reset()

    print(f"Rewards: min={min(rewards):.2f}, max={max(rewards):.2f}, mean={np.mean(rewards):.2f}")
    print(f"Episodes completed: {sum(dones)}")
    print(f"Avg episode length: {num_steps / max(sum(dones), 1):.1f}")

test_environment(env)
```

### Monitor Training Health

```python
class TrainingMonitor:
    def __init__(self, patience=50):
        self.patience = patience
        self.best_reward = float('-inf')
        self.counter = 0
        self.history = []

    def update(self, reward):
        self.history.append(reward)

        if reward > self.best_reward:
            self.best_reward = reward
            self.counter = 0
            return "improving"
        else:
            self.counter += 1
            if self.counter >= self.patience:
                return "stalled"
            return "stable"

    def summary(self):
        recent = self.history[-100:] if len(self.history) > 100 else self.history
        return {
            "best": self.best_reward,
            "recent_mean": np.mean(recent),
            "recent_std": np.std(recent),
            "trend": "up" if len(recent) > 10 and np.mean(recent[-10:]) > np.mean(recent[:10]) else "flat"
        }

monitor = TrainingMonitor()
```

---

## 7. When to Stop Training

RL training doesn't have a clear stopping point. Consider stopping when:

1. **Performance plateaus:** Rolling average hasn't improved for N batches
2. **Solved:** Agent achieves target performance (e.g., CartPole score 500)
3. **Time/compute budget:** You've used your allocated resources
4. **Overfitting signs:** Performance on held-out episodes decreases

```python
# Example early stopping
if monitor.update(avg_reward) == "stalled":
    print("Training stalled, stopping early")
    break

# Or target-based
if np.mean(episode_rewards) >= 475:  # CartPole "solved"
    print("Environment solved!")
    break
```

---

## Summary

| Issue | First Thing to Check |
|-------|---------------------|
| No learning | Exploration (ε), learning rate |
| Unstable | Gradient clipping, target network updates |
| Slow | Parallel environments, batch size |
| Memory | LazyMemmapStorage, smaller network |
| Stuck | Buffer diversity, episode termination |

Remember: RL is sensitive to hyperparameters. If it's not working, try changing learning rate by 10x first!
