# Module 5: Information Extraction (NER)

**Named Entity Recognition (NER)** is a subtask of information extraction that seeks to locate and classify named entities mentioned in unstructured text into pre-defined categories such as person names, organizations, locations, medical codes, time expressions, quantities, monetary values, percentages, etc.

🔗 **Connection:** NER is similar to text classification (Module 3), but instead of classifying entire documents, it classifies individual words or phrases. The model predicts a label for each token: is this word part of a PERSON name? An ORG? A LOCATION?

## 1. Setup
```python
import spacy
from spacy import displacy

# Load the model
nlp = spacy.load("en_core_web_sm")
```

## 2. Basic NER
When we process text with spaCy, it automatically identifies entities.

```python
text = "Apple is looking at buying a U.K. startup for $1 billion. Steve Jobs founded the company in California."

doc = nlp(text)

print(f"{'Text':20} | {'Label':10} | {'Explanation'}")
print("-" * 50)

for ent in doc.ents:
    print(f"{ent.text:20} | {ent.label_:10} | {spacy.explain(ent.label_)}")
```

💡 **DS Application:** NER automates data extraction pipelines: parsing resumes for candidate screening, extracting invoice details for accounting, identifying medical entities in clinical notes, routing support tickets by product mentions, and analyzing financial reports for stock symbols and amounts.

⚠️ **Common Issue:** Pre-trained models make mistakes on domain-specific entities. "Apple" might be tagged as ORG (correct) or as a fruit (wrong), depending on context. For specialized domains (legal, medical, finance), consider fine-tuning on your own annotated data.

## 3. Visualizing Entities
One of the best features of spaCy is `displacy`, which highlights entities directly in the text. This is great for debugging or building dashboards.

```python
# In a Jupyter Notebook/Colab, we use 'ent' style
displacy.render(doc, style="ent", jupyter=True)
```

⚡ **Best Practice:** Always manually review NER predictions on a sample before deploying to production. Models are typically 85-95% accurate, which means 1 in 20 entities might be wrong. For critical applications (legal, medical), human-in-the-loop verification is essential.

## 4. Why use NER?
NER is extremely useful for:
*   **Search**: Indexing documents by the people or companies mentioned in them.
*   **Customer Support**: Automatically identifying the product or order ID mentioned in an email.
*   **Finance**: Extracting stock symbols or dollar amounts from news articles.

⚡ **Best Practice:** For recurring entity types (e.g., product codes, internal IDs), rule-based extraction using regex or custom spaCy rules often outperforms ML models. Save the expensive ML models for ambiguous cases (person names, organizations). Hybrid approaches (rules + ML) work best.

## 5. Exercises

### Exercise 1
Process the following sentence and print only the entities labeled as `PERSON`.
`"Barack Obama was born in Hawaii. He was the 44th president of the United States."`

```python
# Your code here
```

### Exercise 2
Take a news snippet from today (or any recent event) and visualize the entities. Are there any mistakes?

```python
# Your code here
```

### Exercise 3
Create a function that takes a list of sentences and returns a dictionary where the keys are the entity labels (e.g., `ORG`) and the values are lists of the unique entities found for that label.

```python
sentences = [
    "Google is based in Mountain View.",
    "Microsoft was founded by Bill Gates.",
    "Amazon is hiring in Seattle."
]
# Your code here
```

### Exercise 4
Sometimes NER models make mistakes. For example, "Apple" could be a fruit or a company. How does spaCy know which one it is? (Hint: Think about context).

```
Your answer here:
```
