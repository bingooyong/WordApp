import nltk
import warnings
warnings.filterwarnings("ignore")

try:
    from nltk.corpus import wordnet as wn
except LookupError:
    nltk.download('wordnet')
    nltk.download('omw-1.4')
    from nltk.corpus import wordnet as wn

def test_word_lookup(word):
    print(f"Testing word: '{word}'")
    
    # 1. Direct lookup
    synsets = wn.synsets(word)
    print(f"Direct lookup found {len(synsets)} synsets")
    for s in synsets:
        lemmas = s.lemmas(lang='cmn')
        print(f"  {s.name()} ({s.pos()}): {[l.name() for l in lemmas]}")

    # 2. Lemmatized lookup (adjective)
    lemmatizer = nltk.WordNetLemmatizer()
    lemma_a = lemmatizer.lemmatize(word, 'a')
    if lemma_a != word:
        print(f"\nLemmatized (adj) '{lemma_a}' lookup:")
        synsets_a = wn.synsets(lemma_a)
        for s in synsets_a:
            lemmas = s.lemmas(lang='cmn')
            print(f"  {s.name()} ({s.pos()}): {[l.name() for l in lemmas]}")
            
    # 3. Check derivationally related forms (e.g. afford -> affordable)
    # Sometimes OMW has translations for the root but not the derived form?
    # Or vice versa. Let's see if we can bridge the gap.
    
    # Let's try to see if we can find definitions in English if Chinese is missing
    # to confirm WordNet actually has the concept.

if __name__ == "__main__":
    test_word_lookup("affordable")
