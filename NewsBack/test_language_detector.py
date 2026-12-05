"""
test_language_detector.py
--------------------------
Unit tests for language_detector.py.
"""

import unittest
from language_detector import detect_language, is_marathi, get_language_details


class TestLanguageDetector(unittest.TestCase):
    def test_marathi_headlines(self):
        marathi_samples = [
            "राज्यात दुष्काळ जाहीर होताच राधाकृष्ण विखे पाटील दिल्लीत दाखल",
            "पालघर भागाला भूकंपाचा हादरा, नागरिकांत मोठी घबराट",
            "लालबागच्या गर्दीत चोरांचा सुळसुळाट; भक्तांचे दागिने, मोबाईल चोरीला",
            "अखेर महाराष्ट्रात दुष्काळ जाहीर, शेतकऱ्यांना प्रत्यक्षात मदत कधी?",
            "विनोद कांबळीची पेन्शनमध्ये गुजराण होते का? नेटकऱ्यांची चर्चा",
            "पुणे शहरात मेट्रोच्या तिसऱ्या टप्प्याचे काम वेगाने सुरू",
            "मुंबई-गोवा महामार्गावरील खड्ड्यांमुळे चाकरमान्यांचे हाल",
        ]
        for s in marathi_samples:
            with self.subTest(sample=s):
                self.assertTrue(is_marathi(s), f"Failed to identify Marathi for: {s}")
                self.assertEqual(detect_language(s), "mr")

    def test_hindi_headlines(self):
        hindi_samples = [
            "प्रधानमंत्री नरेंद्र मोदी ने आज नई दिल्ली में उच्चस्तरीय बैठक की अध्यक्षता की",
            "सुप्रीम कोर्ट ने चुनावी बॉन्ड योजना को असंवैधानिक घोषित किया था",
            "भारतीय अंतरिक्ष अनुसंधान संगठन ने नया उपग्रह सफलतापूर्वक प्रक्षेपित किया",
            "उत्तर प्रदेश में भारी बारिश के कारण कई जिलों में स्कूल बंद किए गए",
        ]
        for s in hindi_samples:
            with self.subTest(sample=s):
                self.assertFalse(is_marathi(s), f"Should not be Marathi: {s}")
                self.assertEqual(detect_language(s), "hi")

    def test_english_headlines(self):
        english_samples = [
            "RBI keeps repo rate unchanged at 6.5 percent amid inflation concerns",
            "Sensex surges 500 points led by banking and IT stocks in early trade",
            "ISRO successfully launches new earth observation satellite from Sriharikota",
        ]
        for s in english_samples:
            with self.subTest(sample=s):
                self.assertFalse(is_marathi(s))
                self.assertEqual(detect_language(s), "en")

    def test_empty_and_noise(self):
        self.assertFalse(is_marathi(""))
        self.assertFalse(is_marathi("   "))
        self.assertEqual(detect_language("123456 !!! ???"), "unknown")


if __name__ == "__main__":
    unittest.main()
