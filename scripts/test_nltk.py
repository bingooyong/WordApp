import nltk
import ssl

try:
    _create_unverified_https_context = ssl._create_unverified_context
except AttributeError:
    pass
else:
    ssl._create_default_https_context = _create_unverified_https_context

def test_nltk_chinese():
    try:
        nltk.data.find('corpora/wordnet.zip')
        nltk.data.find('corpora/omw-1.4.zip')
    except LookupError:
        print("Downloading nltk data...")
        nltk.download('wordnet')
        nltk.download('omw-1.4')
        nltk.download('averaged_perceptron_tagger')
        nltk.download('universal_tagset')

    from nltk.corpus import wordnet as wn

    word = "computer"
    print(f"Testing word: {word}")
    
    synsets = wn.synsets(word)
    if not synsets:
        print("No synsets found.")
        return

    print("Synsets found.")
    for syn in synsets:
        print(f"POS: {syn.pos()}")
        # Get Chinese lemmas
        lemmas = syn.lemmas(lang='cmn')
        if lemmas:
            print(f"Chinese Meanings: {', '.join([l.name() for l in lemmas])}")
        else:
            print("No Chinese lemmas found for this synset.")

if __name__ == "__main__":
    test_nltk_chinese()
