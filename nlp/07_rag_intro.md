# Module 7: Intro to GenAI & RAG

**RAG** stands for **Retrieval-Augmented Generation**. It is the most common way companies use Large Language Models (LLMs) today.

🔗 **Connection - Building on Everything:** RAG combines techniques from across this entire course:
- **Module 2 (Vectors)**: Understanding how text becomes numbers
- **Module 4 (Embeddings)**: Semantic search to find relevant documents
- **Module 6 (Transformers)**: LLMs that generate human-like responses

RAG is where it all comes together to build practical AI applications.

## 1. The Problem with LLMs
LLMs (like GPT-4) are trained on public data up to a certain date. They:
1.  Don't know about **private** data (your company's docs, your emails).
2.  Don't know about **recent** events.
3.  Sometimes **hallucinate** (make things up confidently).

## 2. The RAG Solution
Instead of training a model on your data, you:
1.  **Retrieve**: Find the most relevant chunks of text from your documents (using **Semantic Search** from Module 4).
2.  **Augment**: Paste those chunks into a "Prompt" for the LLM.
3.  **Generate**: Ask the LLM to "Answer the question ONLY using the provided context."

💡 **DS Application:** RAG is how companies deploy LLMs in production without fine-tuning. Benefits over fine-tuning:
- **Cost**: $0 training vs $10k-100k for fine-tuning
- **Time**: Hours to set up vs weeks of training
- **Privacy**: Your data stays in your vector DB, never sent to train OpenAI's models
- **Updates**: Add new documents instantly vs retrain entire model

Use cases: Customer support bots over docs, legal contract Q&A, internal knowledge search, medical literature assistants.

## 3. A Simple "Mock" RAG System
Let's build the logic using what we learned.

```python
from sentence_transformers import SentenceTransformer, util
import torch

# 1. Our "Knowledge Base" (Private Documents)
documents = [
    "The employee handbook says we have unlimited vacation time.",
    "The office is closed on Fridays during the summer.",
    "Our company was founded in 1998 by a group of engineers.",
    "Expense reports must be submitted by the end of the month."
]

# 2. Setup the Retriever (from Module 4)
retriever_model = SentenceTransformer('all-MiniLM-L6-v2')
doc_embeddings = retriever_model.encode(documents, convert_to_tensor=True)

def mock_rag(query):
    # STEP 1: RETRIEVE
    query_emb = retriever_model.encode(query, convert_to_tensor=True)
    hits = util.semantic_search(query_emb, doc_embeddings, top_k=1)
    relevant_doc = documents[hits[0][0]['corpus_id']]
    
    # STEP 2: AUGMENT (The Prompt)
    prompt = f"""
    You are a helpful assistant. Answer the user's question using ONLY the context provided.
    
    CONTEXT: {relevant_doc}
    QUESTION: {query}
    ANSWER:
    """
    
    # STEP 3: GENERATE
    # In a real system, you'd send this prompt to OpenAI or a local Llama model.
    # For now, we'll just show the generated prompt.
    print(f"--- GENERATED PROMPT ---\n{prompt}")

mock_rag("What is the policy on summer Fridays?")
```

⚠️ **Common Issue:** If retrieval fails (finds wrong documents), the LLM will hallucinate or say "I don't know." Common causes:
- **Chunk size**: Too large (noise) or too small (lost context). Sweet spot: 200-500 tokens with 10-20% overlap.
- **Poor embeddings**: Generic models fail on domain-specific text. Use specialized models or fine-tune.
- **Bad queries**: User question phrased differently than documents. Consider query expansion or rewriting.

## 4. Key Components of RAG
*   **Vector Database**: A place to store your embeddings so you can search millions of documents in milliseconds (e.g., Pinecone, Chroma, FAISS).
*   **LLM**: The brain that reads the retrieved context and writes the answer (e.g., GPT-4, Llama 3).
*   **Orchestrator**: Frameworks like **LangChain** or **LlamaIndex** that connect all the pieces.

⚡ **Best Practice:** Chunk size is critical. Too small chunks (<100 tokens) lose context: "unlimited vacation" might be in one chunk while "must be approved by manager" is in another. Too large (>1000 tokens) includes irrelevant noise. Start with 300-500 tokens and 50-100 token overlap between chunks.

⚡ **Best Practice:** When to use each approach:
- **RAG**: When you need up-to-date info, private data, or interpretability (you can see what documents were retrieved)
- **Fine-tuning**: When you need consistent style/tone or domain-specific reasoning (e.g., medical diagnosis)
- **Prompt engineering**: When the task is simple and GPT-4 can handle it out-of-the-box

Most production systems use RAG as the default, falling back to fine-tuning only when RAG's accuracy isn't sufficient.

## 5. Exercises

### Exercise 1
Explain why RAG is usually cheaper and safer than "fine-tuning" (re-training) a model on your private data.

```
Your answer here:
```

### Exercise 2
Add a new document to the `documents` list about the "Remote Work Policy" and test the `mock_rag` function with a related question.

```python
# Your code here
```

### Exercise 3
What happens to a RAG system if the **Retrieval** step fails (i.e., it finds the wrong document)? How would the LLM's answer change?

```
Your answer here:
```

### Exercise 4 (Capstone)
Look at the syllabus we've covered. Which modules are most critical for building a RAG system?

```
Your answer here:
```
