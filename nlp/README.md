# Natural Language Processing: Crash Course

Welcome to the **NLP Crash Course**. This series of modules is designed to take you from raw text data to building modern, semantic AI applications.

## 🎯 Goal
To provide a hands-on introduction to Natural Language Processing using modern libraries and techniques. We focus on practical application—moving quickly from "how text works" to "how to build things with text."

## 🛠️ Technology Stack
*   **Preprocessing:** [spaCy](https://spacy.io/) (Industrial-strength NLP).
*   **Machine Learning:** [scikit-learn](https://scikit-learn.org/).
*   **Transformers & LLMs:** [Hugging Face](https://huggingface.co/) (`transformers`, `sentence-transformers`).
*   **Interface:** Jupyter Notebooks / Google Colab.

## 📂 Course Structure
1.  **[01_preprocessing.md](01_preprocessing.md)**: Cleaning text, Lemmatization, and Regex.
2.  **[02_vectors.md](02_vectors.md)**: Turning words into numbers (TF-IDF, Bag of Words).
3.  **[03_classification.md](03_classification.md)**: Building a sentiment analyzer.
4.  **[04_embeddings.md](04_embeddings.md)**: Semantic meaning with dense vectors.
5.  **[05_ner.md](05_ner.md)**: Named Entity Recognition (Extracting names, dates, etc.).
6.  **[06_transformers.md](06_transformers.md)**: Using pre-trained models for Summarization & Translation.
7.  **[07_rag_intro.md](07_rag_intro.md)**: Introduction to Retrieval-Augmented Generation.

## 🚀 How to Use
These files are formatted as **Jupytext Markdown**.

### Google Colab
1.  Open [Google Colab](https://colab.research.google.com/).
2.  Upload the `.md` file for the module you want to study.
3.  Colab will automatically recognize the code blocks and let you run them.

### Local Environment
1.  Install the requirements:
    ```bash
    pip install spacy scikit-learn transformers sentence-transformers jupytext pandas
    ```
2.  Open the files in VS Code or Jupyter Lab.
