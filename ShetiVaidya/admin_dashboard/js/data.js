/**
 * ShetiVaidya (शेतीवैद्य) Admin Dashboard
 * Initial Seed Data & Configurations
 */

window.SHETI_DATA = {
  crops: [
    {
      id: "cotton",
      nameMarathi: "कापूस",
      nameEnglish: "Cotton",
      icon: "🌿",
      focusMarathi: "बोंडअळी, रसशोषक किडी व खत व्यवस्थापन"
    },
    {
      id: "soybean",
      nameMarathi: "सोयाबीन",
      nameEnglish: "Soybean",
      icon: "🌱",
      focusMarathi: "खोडकीड, पिवळा मोझॅक व तण व्यवस्थापन"
    },
    {
      id: "sugarcane",
      nameMarathi: "ऊस",
      nameEnglish: "Sugarcane",
      icon: "🎋",
      focusMarathi: "हुमणी कीड, कांडी कीड व खत नियोजन"
    },
    {
      id: "onion",
      nameMarathi: "कांदा",
      nameEnglish: "Onion",
      icon: "🧅",
      focusMarathi: "जांभळा करपा, थ्रिप्स नियंत्रण व साठवणूक"
    },
    {
      id: "wheat",
      nameMarathi: "गहू",
      nameEnglish: "Wheat",
      icon: "🌾",
      focusMarathi: "तांबेरा, उंदीर नियंत्रण व पाणी नियोजन"
    },
    {
      id: "pulses",
      nameMarathi: "तूर / हरभरा",
      nameEnglish: "Pulses (Tur/Gram)",
      icon: "🫘",
      focusMarathi: "मर रोग, घाटे अळी व फवारणी वेळापत्रक"
    },
    {
      id: "fruits",
      nameMarathi: "द्राक्षे / डाळिंब",
      nameEnglish: "Fruits (Grapes/Pomegranate)",
      icon: "🍇",
      focusMarathi: "डाऊनी, भुरी, तेल्या रोग व छाटणी मार्गदर्शन"
    },
    {
      id: "vegetables",
      nameMarathi: "भाजीपाला",
      nameEnglish: "Vegetables",
      icon: "🥦",
      focusMarathi: "टोमॅटो, मिरची, वांगी, कोबी कीड-रोग नियंत्रण"
    }
  ],

  initialExperts: [
    {
      id: "exp_1",
      nameMarathi: "तज्ज्ञ राजेश देशमुख",
      nameEnglish: "Dr. Rajesh Deshmukh",
      qualificationMarathi: "एम.एस्सी. (कृषी कीटकशास्त्र), केव्हीके",
      specialtyMarathi: "कापूस, तूर व कीड व्यवस्थापन तज्ज्ञ",
      experienceYears: 12,
      rating: 4.9,
      initials: "रादे",
      supportedCropIds: ["cotton", "pulses", "soybean"],
      phone: "9822012345",
      email: "rajesh.deshmukh@shetivaidya.in",
      location: "बारामती, पुणे",
      status: "active",
      consultationsCount: 1420,
      registeredDate: "2025-06-15",
      bioMarathi: "१२ वर्षांहून अधिक काळ कापूस व कडधान्य पिकांवरील बोंडअळी, रसशोषक किडी व एकात्मिक कीड व्यवस्थापनावर (IPM) शेतकरी मार्गदर्शन."
    },
    {
      id: "exp_2",
      nameMarathi: "प्रा. स्नेहलता पाटील",
      nameEnglish: "Prof. Snehalata Patil",
      qualificationMarathi: "पीएच.डी. (वनस्पती रोगशास्त्र)",
      specialtyMarathi: "कांदा, गहू व रोग नियंत्रण तज्ज्ञ",
      experienceYears: 9,
      rating: 4.8,
      initials: "स्नेपा",
      supportedCropIds: ["onion", "wheat", "vegetables"],
      phone: "9822098765",
      email: "snehalata.patil@shetivaidya.in",
      location: "निफाड, नाशिक",
      status: "active",
      consultationsCount: 980,
      registeredDate: "2025-08-10",
      bioMarathi: "कांदा साठवणूक, जांभळा करपा व भाजीपाला पिकांवरील बुरशीजन्य रोगांचे निदान आणि सेंद्रिय व जैविक औषधांचे मार्गदर्शन."
    },
    {
      id: "exp_3",
      nameMarathi: "तज्ज्ञ अमोल जाधव",
      nameEnglish: "Expert Amol Jadhav",
      qualificationMarathi: "एम.एस्सी. (उद्यानविद्या व मृदाशास्त्र)",
      specialtyMarathi: "ऊस व फळबाग पोषण सल्लागार",
      experienceYears: 11,
      rating: 4.9,
      initials: "अजा",
      supportedCropIds: ["sugarcane", "fruits"],
      phone: "9850112233",
      email: "amol.jadhav@shetivaidya.in",
      location: "कोल्हापूर",
      status: "busy",
      consultationsCount: 1150,
      registeredDate: "2025-09-01",
      bioMarathi: "ऊस उत्पादन वाढ, बेणे प्रक्रिया, हुमणी कीड नियंत्रण व द्राक्ष-डाळिंब बागांचे सूक्ष्म अन्नद्रव्य व्यवस्थापन."
    },
    {
      id: "exp_4",
      nameMarathi: "तज्ज्ञ गणेश गायकवाड",
      nameEnglish: "Expert Ganesh Gaikwad",
      qualificationMarathi: "एम.एस्सी. (मृदा विज्ञान व कृषी रसायनशास्त्र)",
      specialtyMarathi: "माती परीक्षण, सेंद्रिय खते व पोषण तज्ज्ञ",
      experienceYears: 8,
      rating: 4.7,
      initials: "गगा",
      supportedCropIds: ["soybean", "cotton", "wheat"],
      phone: "9766543210",
      email: "ganesh.gaikwad@shetivaidya.in",
      location: "जालना",
      status: "active",
      consultationsCount: 640,
      registeredDate: "2025-11-20",
      bioMarathi: "माती परीक्षण अहवालानुसार खतांची योग्य मात्रा, विद्राव्य खतांचे फर्टिगेशन नियोजन व जमिनीची सुपीकता टिकवणे."
    },
    {
      id: "exp_5",
      nameMarathi: "डॉ. स्वाती भोसले",
      nameEnglish: "Dr. Swati Bhosale",
      qualificationMarathi: "पीएच.डी. (उद्यानविद्या - भाजीपाला पिके)",
      specialtyMarathi: "भाजीपाला, संरक्षित शेती (पॉलीहाऊस) तज्ज्ञ",
      experienceYears: 10,
      rating: 4.9,
      initials: "स्वाभो",
      supportedCropIds: ["vegetables", "fruits", "onion"],
      phone: "9422334455",
      email: "swati.bhosale@shetivaidya.in",
      location: "सातारा",
      status: "active",
      consultationsCount: 890,
      registeredDate: "2025-12-05",
      bioMarathi: "टोमॅटो, मिरची, शिमला मिरची व काकडी पिकांचे पॉलीहाऊस व शेडनेटमधील व्यवस्थापन आणि निर्यातक्षम भाजीपाला उत्पादन."
    },
    {
      id: "exp_6",
      nameMarathi: "तज्ज्ञ विठ्ठल पवार",
      nameEnglish: "Expert Vitthal Pawar",
      qualificationMarathi: "एम.एस्सी. (कृषी विस्तार व कृषी अभियांत्रिकी)",
      specialtyMarathi: "सूक्ष्म सिंचन, तुषार व सेंद्रिय शेती सल्लागार",
      experienceYears: 14,
      rating: 4.8,
      initials: "विप",
      supportedCropIds: ["sugarcane", "pulses", "cotton"],
      phone: "9890123456",
      email: "vitthal.pawar@shetivaidya.in",
      location: "सोलापूर",
      status: "on_leave",
      consultationsCount: 1280,
      registeredDate: "2025-05-18",
      bioMarathi: "ठिबक सिंचन पाणी बचत तंत्रज्ञान, जीवामृत, दशपर्णी अर्क निर्मिती आणि कोरडवाहू शेतीतील तूर-हरभरा उत्पादन."
    }
  ]
};

