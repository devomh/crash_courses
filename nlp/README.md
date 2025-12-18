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
1.  **[01_preprocessing.md](01_preprocessing.md)**: Cleaning text, Lemmatization, and Regex. [![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/devomh/crash_courses/blob/main/nlp/01_preprocessing.ipynb)
2.  **[02_vectors.md](02_vectors.md)**: Turning words into numbers (TF-IDF, Bag of Words). [![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/devomh/crash_courses/blob/main/nlp/02_vectors.ipynb)
3.  **[03_classification.md](03_classification.md)**: Building a sentiment analyzer. [![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/devomh/crash_courses/blob/main/nlp/03_classification.ipynb)
4.  **[04_embeddings.md](04_embeddings.md)**: Semantic meaning with dense vectors. [![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/devomh/crash_courses/blob/main/nlp/04_embeddings.ipynb)
5.  **[05_ner.md](05_ner.md)**: Named Entity Recognition (Extracting names, dates, etc.). [![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/devomh/crash_courses/blob/main/nlp/05_ner.ipynb)
6.  **[06_transformers.md](06_transformers.md)**: Using pre-trained models for Summarization & Translation. [![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/devomh/crash_courses/blob/main/nlp/06_transformers.ipynb)
7.  **[07_rag_intro.md](07_rag_intro.md)**: Introduction to Retrieval-Augmented Generation. [![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/devomh/crash_courses/blob/main/nlp/07_rag_intro.ipynb)

## 🚀 How to Use
These files are formatted as **Jupytext Markdown**.

### Google Colab
1.  Click on the Colab badge next to any module in the Course Structure section above to open it directly in Google Colab.
2.  Run the cells!

### Local Environment
1.  Install the requirements:
    ```bash
    pip install spacy scikit-learn transformers sentence-transformers jupytext pandas
    ```
2.  Open the files in VS Code or Jupyter Lab.
