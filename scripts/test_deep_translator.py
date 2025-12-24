from deep_translator import GoogleTranslator
import time

def test_translation(word):
    print(f"Translating '{word}'...")
    try:
        # Use Google Translator
        translator = GoogleTranslator(source='auto', target='zh-CN')
        translation = translator.translate(word)
        print(f"Result: {translation}")
        return translation
    except Exception as e:
        print(f"Error: {e}")
        return None

if __name__ == "__main__":
    words = ["affordable", "apple", "is", "comprehensive"]
    for w in words:
        test_translation(w)
        time.sleep(1) # Be nice to the API
