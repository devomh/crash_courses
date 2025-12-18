# Module 1: The Basics (Preprocessing)

In NLP, "garbage in, garbage out" is the golden rule. Before a model can understand text, we must clean and structure it. This process is called **preprocessing**.

In this module, we will use **spaCy**, an industry-standard library for advanced Natural Language Processing.

## 1. Setup
Run the following cell to install spaCy and download the small English language model (`en_core_web_sm`).

```python
# Install spaCy
%pip install spacy -q

# Download the English model
!python -m spacy download en_core_web_sm -q

import spacy
import re

# Load the model
nlp = spacy.load("en_core_web_sm")

print("spaCy version:", spacy.__version__)
print("Model loaded successfully!")
```

⚠️ **Common Issue:** If the spaCy model download fails with a timeout or permission error, try `python -m spacy download en_core_web_sm --user` or check your network/firewall settings.

## 2. Tokenization
Tokenization is the process of breaking a string of text into smaller pieces called **tokens** (usually words or punctuation).

```python
text = "Apple is looking at buying U.K. startup for $1 billion."
doc = nlp(text)

# Printing tokens
for token in doc:
    print(token.text)
```

## 3. Stop Words
Stop words are common words (like "the", "is", "at") that usually don't carry significant meaning for analysis. Removing them helps the model focus on the important words.

```python
# Check if a word is a stop word
for token in doc:
    if not token.is_stop:
        print(f"Kept: {token.text}")
    else:
        print(f"Removed (Stop Word): {token.text}")
```

## 4. Lemmatization
Lemmatization reduces a word to its base form (lemma). For example, "running", "ran", and "runs" all have the lemma "run". Unlike **stemming** (which just chops off the end of words), lemmatization is linguistically informed.

```python
text = "The bats were flying and the cats were crying."
doc = nlp(text)

for token in doc:
    print(f"Word: {token.text:10} | Lemma: {token.lemma_}")
```

⚠️ **Common Issue:** Processing very large texts (10,000+ words) at once can cause memory issues. For large documents, split them into smaller chunks or process sentence-by-sentence using `doc.sents`.

## 5. Cleaning with Regex (Regular Expressions)
Sometimes you need to remove noise like HTML tags, numbers, or special characters. Regex is the best tool for this.

```python
text = "Contact us at 555-1234 or visit http://example.com. #NLP #2024"

# Remove URLs
text_no_urls = re.sub(r'http\S+', '', text)

# Remove everything except letters and spaces
text_clean = re.sub(r'[^a-zA-Z\s]', '', text_no_urls)

print(f"Original: {text}")
print(f"Cleaned : {text_clean.strip()}")
```

⚡ **Best Practice:** The level of preprocessing depends on your task. For sentiment analysis, keeping "!" and "?" might be valuable. For topic modeling, aggressive cleaning works better. Always consider what information your downstream model needs.

## 6. Putting it all together
A typical preprocessing function for Data Science looks like this:

```python
def preprocess_text(text):
    # 1. Lowercase and remove non-alphabetic chars
    text = re.sub(r'[^a-zA-Z\s]', '', text.lower())
    
    # 2. Process with spaCy
    doc = nlp(text)
    
    # 3. Lemmatize and remove stop words
    tokens = [token.lemma_ for token in doc if not token.is_stop and not token.is_space]
    
    return " ".join(tokens)

sample = "The quick brown foxes are jumping over the lazy dogs!"
print(f"Preprocessed: {preprocess_text(sample)}")
```

⚡ **Best Practice:** For large datasets, cache the preprocessed results to disk (using pickle or joblib). Preprocessing can take hours for millions of documents, so you don't want to repeat it every time you run your analysis.

## 7. Exercises

### Exercise 1
Tokenize the following sentence and print only the tokens that are **not** punctuation.
(Hint: Use `token.is_punct`)

```python
text = "Hello, world! NLP is amazing, isn't it?"
# Your code here
```

### Exercise 2
Take the following list of words and find their lemmas: `["organized", "organizing", "organizes"]`.

```python
# Your code here
```

### Exercise 3
Use Regex to remove all numbers from this string: `"The year is 2024 and I have 100 points."`

```python
# Your code here
```

### Exercise 4
Create a function that takes a paragraph and returns a list of unique lemmas, excluding stop words and punctuation.

```python
paragraph = "Processing text is a fundamental part of NLP. It involves several steps like cleaning and tokenization."
# Your code here
```
