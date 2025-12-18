# Module 2: Representing Text (Vectors)

Computers don't understand words; they understand numbers. To analyze text, we must convert it into numerical vectors. This is called **Vectorization**.

🔗 **Connection:** We're building on Module 1's preprocessing. While that module cleaned the text, this module transforms clean text into numbers that machine learning models can process.

In this module, we will use **scikit-learn** to transform text into "Count" and "TF-IDF" vectors.

## 1. Setup
```python
import pandas as pd
from sklearn.feature_extraction.text import CountVectorizer, TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

# Sample data
documents = [
    "The cat sat on the mat.",
    "The dog sat on the log.",
    "The cat chased the mouse.",
    "The mouse ate the cheese."
]
```

## 2. Bag of Words (Count Vectorizer)
The simplest way to vectorize text is to count how many times each word appears. Each unique word in the entire dataset becomes a column.

```python
# Initialize the vectorizer
vectorizer = CountVectorizer()

# Fit and transform the documents
bow_matrix = vectorizer.fit_transform(documents)

# Convert to a readable DataFrame
bow_df = pd.DataFrame(
    bow_matrix.toarray(), 
    columns=vectorizer.get_feature_names_out(),
    index=[f"Doc {i+1}" for i in range(len(documents))]
)

print("Bag of Words Matrix:")
print(bow_df)
```

⚠️ **Common Issue:** With large datasets, the vocabulary can grow to hundreds of thousands of words, causing memory issues. Use `max_features=10000` or `min_df=2` to limit vocabulary size.

## 3. TF-IDF (The Smarter Way)
**TF-IDF** stands for Term Frequency-Inverse Document Frequency.
*   **TF**: How often a word appears in *this* document.
*   **IDF**: How rare a word is across *all* documents.

Words like "the" appear everywhere and get a low weight. Words like "mouse" or "log" are more specific and get a higher weight. This is the gold standard for keyword-based search.

```python
tfidf_vectorizer = TfidfVectorizer()
tfidf_matrix = tfidf_vectorizer.fit_transform(documents)

tfidf_df = pd.DataFrame(
    tfidf_matrix.toarray(), 
    columns=tfidf_vectorizer.get_feature_names_out(),
    index=[f"Doc {i+1}" for i in range(len(documents))]
)

print("\nTF-IDF Matrix (Notice how 'the' has a lower value):")
print(tfidf_df.round(2))
```

💡 **DS Application:** TF-IDF powers production search engines like Elasticsearch and is the backbone of spam detection systems. It's still the go-to for keyword search because it's fast, interpretable, and doesn't require GPU resources.

⚡ **Best Practice:** Choose TF-IDF when you need speed and interpretability (e.g., search engines, spam filters). Choose embeddings (Module 4) when you need semantic understanding (e.g., "dog" = "puppy"). TF-IDF is 100x faster but misses synonyms.

## 4. Measuring Similarity (Cosine Similarity)
How "close" are two documents? We use **Cosine Similarity**.
*   `1.0`: Identical meaning (in terms of word usage).
*   `0.0`: Completely different.

```python
# Compare Doc 1 ("The cat sat on the mat") with all others
similarities = cosine_similarity(tfidf_matrix[0:1], tfidf_matrix)

print("\nSimilarity of Doc 1 with others:")
for i, score in enumerate(similarities[0]):
    print(f"Doc 1 vs Doc {i+1}: {score:.4f}")
```

⚠️ **Common Issue:** If a document has no words in common with your vocabulary (e.g., after aggressive stopword removal), it becomes an all-zero vector, and cosine similarity fails. Always check for empty vectors before computing similarity.

⚡ **Best Practice:** TF-IDF vectors are already normalized for cosine similarity. If using raw count vectors, normalize them first with `sklearn.preprocessing.normalize()` to ensure fair comparisons.

🔗 **Connection:** These vectors will become the input features for classification models in Module 3. Each document is now a point in high-dimensional space, and machine learning algorithms learn decision boundaries in that space.

## 5. Exercises

### Exercise 1
Create a `CountVectorizer` that only considers words that appear at least 2 times in the dataset. (Hint: Use the `min_df` parameter).

```python
# Your code here
```

### Exercise 2
Add a new document to the `documents` list: "A cat is a feline." and re-calculate the TF-IDF matrix. Which word has the highest weight in this new document?

```python
# Your code here
```

### Exercise 3
Find the Cosine Similarity between "The cat sat on the mat" and "The cat sat on the rug" using TF-IDF.

```python
# Your code here
```

### Exercise 4
Explain in your own words why TF-IDF is usually better than simple counting for finding the "topic" of a document.

```

```