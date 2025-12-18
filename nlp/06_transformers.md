# Module 6: The Transformer Revolution

The **Transformer** architecture (introduced in the paper "Attention Is All You Need") changed NLP forever. Models like BERT, GPT, and RoBERTa are built on this architecture. They are incredibly powerful because they can process words in relation to all other words in a sentence simultaneously.

🔗 **Connection:** Remember the embeddings from Module 4? Transformer models like BERT are what *generate* those embeddings. Under the hood, `sentence-transformers` uses BERT/RoBERTa-based models to create the dense vectors we used for semantic search.

In this module, we will use the **Hugging Face Transformers** library, which is the world's most popular hub for these models.

## 1. Setup
```python
# Install transformers
%pip install transformers -q

from transformers import pipeline
```

⚠️ **Common Issue:** First-time pipeline usage downloads large models (500MB-2GB). This can timeout on slow connections. If it fails, try a smaller model by specifying `model="distilbert-base-uncased"` for most tasks, or download manually from Hugging Face.

## 2. The Pipeline API
Hugging Face's `pipeline` is the easiest way to use a pre-trained model for a specific task. You don't need to know how the model works; you just need to know what you want it to do.

### Sentiment Analysis (Modern Version)
Unlike our Module 3 model, this one uses a Transformer that understands context much better.

```python
classifier = pipeline("sentiment-analysis")
result = classifier("I didn't think I would like the movie, but it was actually great!")
print(f"Result: {result}")
```

### Summarization
You can summarize long paragraphs into a few sentences.

```python
summarizer = pipeline("summarization")
article = """
The Apollo program, also known as Project Apollo, was the third United States human spaceflight program 
carried out by the National Aeronautics and Space Administration (NASA), which succeeded in landing 
the first humans on the Moon from 1969 to 1972. It was first conceived during Dwight D. Eisenhower's 
administration as a three-person spacecraft to follow the one-person Project Mercury which put the 
first Americans in space. Apollo was later dedicated to President John F. Kennedy's national goal of 
landing a man on the Moon and returning him safely to the Earth by the end of the 1960s.
"""

summary = summarizer(article, max_length=50, min_length=30, do_sample=False)
print(f"Summary: {summary[0]['summary_text']}")
```

⚠️ **Common Issue:** Summarization models have input length limits (typically 512-1024 tokens). Long articles get truncated, losing information. For longer documents, split into chunks, summarize each, then summarize the summaries (extractive-abstractive hybrid).

### Zero-Shot Classification
This is "magic." You can classify text into categories **the model has never seen before** just by describing the categories.

```python
zero_shot = pipeline("zero-shot-classification")
text = "The new iPhone has a better camera and a faster chip."
labels = ["politics", "technology", "sports", "cooking"]

result = zero_shot(text, candidate_labels=labels)
print(f"Text: {text}")
print(f"Top Label: {result['labels'][0]} with score {result['scores'][0]:.4f}")
```

💡 **DS Application:** Pre-trained transformers save months of labeling and training. Zero-shot classification eliminates the need for labeled data entirely - just describe your categories. Companies use this for content moderation, customer intent detection, and rapid prototyping. Time from idea to production: days instead of months.

⚡ **Best Practice:** Choose models based on your constraints. Distilled models (DistilBERT, TinyBERT) are 40% smaller and 60% faster with only 3-5% accuracy loss. For production, speed and cost often matter more than that last 2% accuracy. Test multiple model sizes before deploying.

⚡ **Best Practice:** Zero-shot is amazing for prototyping and edge cases, but if you have labeled data and need high accuracy, fine-tuning beats zero-shot by 10-20%. Use zero-shot when: (1) you have no labeled data, (2) categories change frequently, or (3) you need quick results.

🔗 **Connection:** These transformer pipelines are the "Generation" part of RAG. In Module 7, we'll combine Module 4's semantic search (retrieval) with these transformers (generation) to build question-answering systems over custom documents.

## 3. Exercises

### Exercise 1
Use the `pipeline("translation_en_to_fr")` to translate a sentence from English to French.

```python
# Your code here
```

### Exercise 2
Try the `zero-shot-classification` on a news headline of your choice with labels like `["world", "business", "entertainment"]`.

```python
# Your code here
```

### Exercise 3
Use the `pipeline("question-answering")` to answer the question "When did the first humans land on the Moon?" using the `article` text from Section 2 as context.
(Hint: `qa_pipeline(question=..., context=...)`)

```python
# Your code here
```

### Exercise 4
What is the difference between a "Pre-trained" model and a model you build from scratch (like we did in Module 3)?

```
Your answer here:
```
