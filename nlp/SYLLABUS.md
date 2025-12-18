# Natural Language Processing: Crash Course Syllabus

This course takes you from basic text manipulation to modern semantic search and Large Language Models (LLMs).

## Module 1: The Basics (Preprocessing)
*   **The Pipeline:** Tokenization, Stop Words, Lemmatization vs. Stemming.
*   **Tools:** Introduction to `spaCy` (Industrial strength NLP) vs `NLTK`.
*   **Cleaning:** Regular Expressions (Regex) for noise removal and text normalization.

## Module 2: Representing Text (Vectors)
*   **Count-based Methods:** Bag of Words (BoW) and TF-IDF (Term Frequency-Inverse Document Frequency).
*   **Similarity:** Calculating Cosine Similarity between documents using sparse vectors.
*   **Applications:** Simple search engines and document clustering concepts.

## Module 3: Text Classification (Supervised Learning)
*   **Project:** Building a Sentiment Analyzer or Spam Detector.
*   **Models:** Using `scikit-learn` (Naive Bayes or Logistic Regression) with TF-IDF features.
*   **Evaluation:** Precision, Recall, F1-Score, and the Confusion Matrix.

## Module 4: Semantic Embeddings (Deep Learning Basics)
*   **The Shift:** Moving from keyword matching to semantic meaning.
*   **Library:** Using `sentence-transformers` (Hugging Face) to generate dense vectors.
*   **Semantic Search:** Finding "similar" sentences based on context rather than exact words.

## Module 5: Information Extraction (NER)
*   **Named Entity Recognition (NER):** Pulling Names, Dates, Locations, and Organizations from raw text.
*   **Visualization:** Using `displacy` to highlight entities in text.
*   **Practical Use:** Building automated data extractors.

## Module 6: The Transformer Revolution
*   **Transformers:** High-level understanding of Attention mechanisms and BERT/GPT architectures.
*   **Hugging Face Pipelines:** Using pre-trained models for Summarization, Translation, and Question Answering.
*   **Zero-Shot Classification:** Classifying text without specific training labels.

## Module 7: Intro to GenAI & RAG
*   **Large Language Models (LLMs):** Understanding prompt engineering and model limitations.
*   **RAG (Retrieval-Augmented Generation):** Connecting your own data/knowledge base to an LLM to answer specific questions.
