# Module 3: Text Classification (Supervised Learning)

Text classification is the task of assigning a category to a piece of text. Common examples include:
*   **Sentiment Analysis**: Positive or Negative?
*   **Spam Detection**: Spam or Ham?
*   **Topic Labeling**: Sports, Finance, or Tech?

🔗 **Connection:** We're now using the TF-IDF vectors from Module 2 as features for classification. Each document becomes a point in high-dimensional space, and the classifier learns decision boundaries between categories.

## 1. Setup & Data
We will use a tiny sample dataset of movie reviews.

```python
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.naive_bayes import MultinomialNB
from sklearn.metrics import classification_report, confusion_matrix

data = {
    'text': [
        "I loved this movie, it was fantastic!",
        "The best film I have seen this year.",
        "Absolutely wonderful experience.",
        "A masterpiece of cinema.",
        "I hated this movie, it was boring.",
        "Waste of time and money.",
        "The acting was terrible and the plot was weak.",
        "I fell asleep halfway through.",
        "Truly inspiring and beautiful story.",
        "Don't bother watching this garbage."
    ],
    'sentiment': [1, 1, 1, 1, 0, 0, 0, 0, 1, 0] # 1 = Positive, 0 = Negative
}

df = pd.DataFrame(data)
```

## 2. The Machine Learning Workflow
In NLP, we don't feed raw text to the model. We must:
1.  **Split** data into training and testing sets.
2.  **Vectorize** the text (turn words into numbers).
3.  **Train** the model on the training set.
4.  **Predict** and evaluate on the test set.

```python
# 1. Split
X_train, X_test, y_train, y_test = train_test_split(df['text'], df['sentiment'], test_size=0.3, random_state=42)

⚠️ **Common Issue:** With small datasets, your train/test split might have class imbalance (e.g., all positive reviews in train, all negative in test). Use `stratify=df['sentiment']` in `train_test_split` to maintain class proportions.

# 2. Vectorize
vectorizer = TfidfVectorizer()
X_train_tfidf = vectorizer.fit_transform(X_train)
X_test_tfidf = vectorizer.transform(X_test)

⚡ **Best Practice:** Always `fit` your vectorizer only on training data, then `transform` both train and test sets. Fitting on test data leaks information (the test vocabulary) and artificially inflates your metrics.

# 3. Train
model = MultinomialNB() # Naive Bayes is great for text
model.fit(X_train_tfidf, y_train)

# 4. Predict
y_pred = model.predict(X_test_tfidf)
```

💡 **DS Application:** Text classification powers customer service automation (routing support tickets), brand monitoring (tracking sentiment on social media), and content moderation. Companies save millions by automating these tasks with 85%+ accuracy.

⚠️ **Common Issue:** If your accuracy is suspiciously high (>95% on a first try), check for data leakage. Common causes: test data in training set, using future information, or duplicate samples.

## 3. Evaluation
How do we know if our model is good? We look at **Precision** and **Recall**.

*   **Precision**: When the model says "Positive", how often is it right?
*   **Recall**: Out of all real "Positive" reviews, how many did the model find?

```python
print(classification_report(y_test, y_pred, target_names=['Negative', 'Positive']))
```

🎯 **Metric Selection:** Which metric matters depends on your business context:
- **Spam detection**: Prioritize precision (don't mark legitimate emails as spam - false positives are costly)
- **Disease screening**: Prioritize recall (don't miss sick patients - false negatives are dangerous)
- **Balanced problems**: Use F1-score (harmonic mean of precision and recall)

⚡ **Best Practice:** Never rely on accuracy alone, especially with imbalanced datasets. A spam detector that labels everything as "not spam" achieves 95% accuracy if only 5% of emails are spam, but it's useless.

### Cross-Validation for Reliable Estimates
With small datasets, a single train/test split can be misleading. Cross-validation splits the data multiple times and averages the results.

```python
from sklearn.model_selection import cross_val_score

# 5-fold cross-validation
scores = cross_val_score(model, X_train_tfidf, y_train, cv=5, scoring='f1')
print(f"Cross-validation F1 scores: {scores}")
print(f"Mean F1: {scores.mean():.3f} (+/- {scores.std():.3f})")
```

Use cross-validation when:
- Dataset is small (<10,000 samples)
- Making important production decisions
- Comparing multiple models

### Choosing the Right Model
Quick decision guide:

**Naive Bayes (`MultinomialNB`)**:
- ✅ Very fast training and prediction
- ✅ Works well with small datasets
- ✅ Good baseline
- ❌ Assumes word independence (misses context like "not good")

**Logistic Regression**:
- ✅ More flexible, better with larger datasets
- ✅ Handles word interactions better
- ✅ Provides probability scores
- ❌ Slower than Naive Bayes

**Best practice**: Train both, compare with cross-validation, pick the winner. The 10 minutes spent comparing models can save days of poor predictions.

## 4. Predicting New Text
```python
new_reviews = ["This movie was okay, but a bit slow.", "Pure brilliance!"]
new_tfidf = vectorizer.transform(new_reviews)
predictions = model.predict(new_tfidf)

for review, pred in zip(new_reviews, predictions):
    label = "Positive" if pred == 1 else "Negative"
    print(f"Review: {review} | Prediction: {label}")
```

🔗 **Connection:** TF-IDF works by exact keyword matching. But what if a review says "terrible" and another says "awful"? TF-IDF treats them as completely different, even though they mean the same thing. Module 4 solves this with **embeddings** that understand semantic meaning.

## 5. Exercises

### Exercise 1
Why did we use `.fit_transform()` on the training data but only `.transform()` on the test data?

```
Your answer here:
```

### Exercise 2
The Naive Bayes model is "Naive" because it assumes that every word is independent of the others. Why might this be a problem in a sentence like: "I did not enjoy the movie"?

```
Your answer here:
```

### Exercise 3
Try changing the `MultinomialNB()` to `LogisticRegression()` (you'll need to import it from `sklearn.linear_model`). Does the performance change?

```python
# Your code here
```

### Exercise 4
Create a larger "Fake" dataset with 5 more positive and 5 more negative reviews and retrain the model. Does accuracy improve?
