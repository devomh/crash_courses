# Module 4: Semantic Embeddings (Deep Learning Basics)

In the previous modules, we used TF-IDF. But TF-IDF has a flaw: it only cares about exact word matches.
*   "The dog is happy"
*   "The canine is joyful"

To TF-IDF, these sentences share 0 similarity. To a human, they are identical. **Embeddings** solve this by representing sentences as dense vectors of numbers that capture **meaning**.

🔗 **Connection:** Moving from TF-IDF to embeddings is a paradigm shift:
- **TF-IDF (Module 2)**: Sparse vectors (thousands of dimensions, mostly zeros), exact keyword matching, fast but dumb
- **Embeddings (Module 4)**: Dense vectors (hundreds of dimensions, all meaningful), semantic understanding, slower but smart

Think of TF-IDF as a dictionary lookup and embeddings as understanding language.

## 1. Setup
We will use the `sentence-transformers` library, which provides access to state-of-the-art models from Hugging Face.

```python
# Install the library
%pip install sentence-transformers -q

from sentence_transformers import SentenceTransformer, util
import torch

# Load a small, fast model
model = SentenceTransformer('all-MiniLM-L6-v2')

print("Model loaded!")
```

⚠️ **Common Issue:** First-time model downloads can be 100MB+ and may timeout. If download fails, manually download from [Hugging Face](https://huggingface.co/sentence-transformers/all-MiniLM-L6-v2) or use a smaller model. Also note: CPU is fine for this model, but larger models may need GPU.

## 2. Generating Embeddings
Each sentence is converted into a list of 384 numbers (for this specific model).

```python
sentences = [
    "A man is eating food.",
    "A man is eating a piece of bread.",
    "The girl is carrying a baby.",
    "A man is riding a horse.",
    "A woman is playing violin.",
    "Two men pushed carts through the woods.",
    "A man is riding a white horse on an enclosed ground.",
    "A monkey is playing drums.",
    "Someone in a gorilla costume is playing a set of drums."
]

# Compute embeddings
embeddings = model.encode(sentences, convert_to_tensor=True)

print(f"Shape of embeddings matrix: {embeddings.shape}")
# Each row is a sentence, each column is a dimension of 'meaning'
```

⚡ **Best Practice:** Generating embeddings is computationally expensive. For large datasets (100k+ documents), process in batches (`batch_size=32`) and cache the results. Re-encoding the same documents repeatedly wastes hours of compute time.

## 3. Semantic Search
We can find the most relevant sentence to a user query, even if the query uses different words!

```python
query = "A person is playing a musical instrument"
query_embedding = model.encode(query, convert_to_tensor=True)

# Compute cosine similarity between query and all sentences
hits = util.semantic_search(query_embedding, embeddings, top_k=3)

print(f"Query: {query}\n")
for hit in hits[0]:
    print(f"Match: {sentences[hit['corpus_id']]}:50} | Score: {hit['score']:.4f}")
```

💡 **DS Application:** Semantic search powers modern search engines (Google, Bing), recommendation systems (Netflix, Spotify), duplicate detection (support tickets, bug reports), and content discovery. It's also the foundation of RAG systems (Module 7).

⚠️ **Common Issue:** Embeddings work best on text similar to their training data. If you trained on news articles but search medical records, results will be poor. For domain-specific applications, consider fine-tuned models or domain-specific embedding models.

⚡ **Best Practice:** Choosing `top_k` matters. Too small (k=1) and you miss relevant results. Too large (k=100) and you include noise. Start with k=5-10 and tune based on your application. For RAG systems, k=3-5 typically works best.

🔗 **Connection:** This semantic search technique is the "R" (Retrieval) in RAG (Retrieval-Augmented Generation) from Module 7. We'll use these embeddings to find relevant documents, then feed them to an LLM for answering questions.

## 4. Visualizing Clusters (Optional Concept)
In a Data Science project, you might plot these 384 dimensions in a 2D space (using a technique called PCA or t-SNE) to see which topics group together.

## 5. Exercises

### Exercise 1
Which two sentences in our `sentences` list do you think will have the highest similarity score? Use `util.cos_sim` to verify your guess.

```python
# Your code here
```

### Exercise 2
Add your own sentence to the list and find the top 3 most similar existing sentences.

```python
# Your code here
```

### Exercise 3
Search for the query "an animal is moving". Does it correctly find the sentences about horses and monkeys?

```python
# Your code here
```

### Exercise 4 (Thought Question)
Embeddings take much more computer power (and time) to generate than TF-IDF. When would you use TF-IDF instead of Embeddings?

```
Your answer here:
```
