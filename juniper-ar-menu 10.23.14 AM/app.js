import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';

/* ─── Menu Data ─── */
const makeDish = (name, price, ingredients, tags = ['Vegetarian'], model) => ({
  name,
  description: ingredients.slice(0, 4).join(' · '),
  ingredients,
  price,
  tags,
  ...(model ? { model } : {})
});

const categories = [
  {
    name: 'Breakfast',
    image: './images/starters.jpg',
    dishes: [
      makeDish('Plain Paratha', '₹30', ['Whole wheat flour', 'Ghee', 'Salt']),
      makeDish('Aloo Paratha', '₹40', ['Whole wheat flour', 'Potato', 'Cumin', 'Ghee']),
      makeDish('Onion Paratha', '₹50', ['Whole wheat flour', 'Onion', 'Green chilli', 'Ghee']),
      makeDish('Paneer Paratha', '₹60', ['Whole wheat flour', 'Paneer', 'Coriander', 'Ghee']),
      makeDish('Gobi Paratha', '₹40', ['Whole wheat flour', 'Cauliflower', 'Ginger', 'Ghee']),
      makeDish('Onion Aloo Paratha', '₹45', ['Whole wheat flour', 'Onion', 'Potato', 'Ghee']),
      makeDish('Onion Paneer Paratha', '₹55', ['Whole wheat flour', 'Onion', 'Paneer', 'Ghee']),
      makeDish('Aloo Puri', '₹50', ['Potato', 'Whole wheat flour', 'Cumin', 'Oil']),
      makeDish('Chole Bhature', '₹70', ['Chickpeas', 'Refined flour', 'Tomato', 'Cumin']),
      makeDish('Poha', '₹50', ['Flattened rice', 'Peanut', 'Onion', 'Curry leaves']),
      makeDish('Pav Bhaji', '₹60', ['Potato', 'Mixed vegetables', 'Pav', 'Butter']),
      makeDish('Bread Butter', '₹25', ['Bread', 'Butter']),
      makeDish('Bread Cheese Garlic (4 pcs)', '₹80', ['Bread', 'Cheese', 'Garlic', 'Butter']),
      makeDish('Bread Garlic (4 pcs)', '₹60', ['Bread', 'Garlic', 'Butter', 'Coriander']),
      makeDish('Bread Omelette', '₹25', ['Bread', 'Egg', 'Onion', 'Green chilli'], ['Non-vegetarian']),
      makeDish('Plain Omelette', '₹30', ['Egg', 'Salt', 'Black pepper'], ['Non-vegetarian']),
      makeDish('Masala Omelette', '₹50', ['Egg', 'Onion', 'Tomato', 'Green chilli'], ['Non-vegetarian']),
      makeDish('Masala Cheese Omelette', '₹60', ['Egg', 'Cheese', 'Onion', 'Green chilli'], ['Non-vegetarian']),
      makeDish('Paneer Sandwich', '₹70', ['Bread', 'Paneer', 'Capsicum', 'Mint chutney']),
      makeDish('Aloo Sandwich', '₹50', ['Bread', 'Potato', 'Onion', 'Green chutney']),
      makeDish('Chilli Cheese Toast', '₹50', ['Bread', 'Cheese', 'Green chilli', 'Butter']),
      makeDish('Veg Sandwich (4 pcs)', '₹45', ['Bread', 'Cucumber', 'Tomato', 'Lettuce']),
      makeDish('Veg Grilled Sandwich (4 pcs)', '₹55', ['Bread', 'Potato', 'Capsicum', 'Cheese']),
      makeDish('Veg Cheese Grilled Sandwich (4 pcs)', '₹70', ['Bread', 'Mixed vegetables', 'Cheese', 'Butter']),
      makeDish('Cheese Sandwich (4 pcs)', '₹65', ['Bread', 'Cheese', 'Butter']),
      makeDish('Grilled Cheese Sandwich (4 pcs)', '₹70', ['Bread', 'Cheese', 'Butter', 'Oregano']),
      makeDish('Grilled Sandwich (4 pcs)', '₹55', ['Bread', 'Potato', 'Onion', 'Capsicum']),
      makeDish('Macaroni Vegetable', '₹50', ['Macaroni', 'Mixed vegetables', 'Tomato sauce', 'Herbs']),
      makeDish('Pasta with Mix Sauce', '₹80', ['Pasta', 'Tomato sauce', 'White sauce', 'Cheese']),
      makeDish('Pasta with Red Sauce', '₹80', ['Pasta', 'Tomato', 'Garlic', 'Basil']),
      makeDish('Pasta with White Sauce', '₹80', ['Pasta', 'Milk', 'Butter', 'Cheese']),
      makeDish('Samosa', '₹15', ['Potato', 'Peas', 'Refined flour', 'Spices']),
      makeDish('Paneer Patties', '₹25', ['Pastry', 'Paneer', 'Capsicum', 'Spices']),
      makeDish('Vada Pav', '₹50', ['Potato fritter', 'Pav', 'Garlic chutney', 'Green chutney', 'Coriander'], ['Vegetarian', 'Vegan'], './vadapav.glb'),
      makeDish('Veg Hot Dog', '₹40', ['Hot dog bun', 'Vegetable sausage', 'Onion', 'Sauce'])
    ]
  },
  {
    name: 'Chinese',
    image: './images/starters.jpg',
    dishes: [
      makeDish('French Fries', '₹57', ['Potato', 'Oil', 'Salt']),
      makeDish('Honey Chilli Potato', '₹80', ['Potato', 'Honey', 'Chilli', 'Sesame']),
      makeDish('Chilli Crispy Potato', '₹70', ['Potato', 'Capsicum', 'Onion', 'Chilli sauce']),
      makeDish('Chilli Mushroom', '₹90', ['Mushroom', 'Capsicum', 'Onion', 'Soy sauce']),
      makeDish('Chilli Paneer Dry (6 pcs)', '₹110', ['Paneer', 'Capsicum', 'Onion', 'Soy sauce']),
      makeDish('Spring Roll (2 pcs)', '₹50', ['Spring roll pastry', 'Cabbage', 'Carrot', 'Bean sprouts']),
      makeDish('Veg Manchurian (6 pcs)', '₹80', ['Cabbage', 'Carrot', 'Corn flour', 'Manchurian sauce']),
      makeDish('Chilli Paneer Gravy (6 pcs)', '₹130', ['Paneer', 'Capsicum', 'Onion', 'Chilli gravy']),
      makeDish('Chilli Garlic Noodles', '₹60', ['Noodles', 'Garlic', 'Chilli', 'Spring onion']),
      makeDish('Hakka Noodles', '₹60', ['Noodles', 'Cabbage', 'Carrot', 'Soy sauce']),
      makeDish('Veg Noodles', '₹50', ['Noodles', 'Mixed vegetables', 'Soy sauce', 'Spring onion']),
      makeDish('Chopsuey', '₹70', ['Crispy noodles', 'Mixed vegetables', 'Sweet and sour sauce']),
      makeDish('Fried Rice', '₹50 / ₹90', ['Rice', 'Mixed vegetables', 'Soy sauce', 'Spring onion']),
      makeDish('Momos Dimsum (6 pcs)', '₹50 / ₹90', ['Momo wrappers', 'Cabbage', 'Carrot', 'Garlic']),
      makeDish('Fried Momo (6 pcs)', '₹70 / ₹90', ['Momos', 'Oil', 'Chilli sauce', 'Garlic']),
      makeDish('Paneer Momo (6 pcs)', '₹50 / ₹90', ['Momo wrappers', 'Paneer', 'Cabbage', 'Garlic']),
      makeDish('Plain Maggi', '₹30', ['Instant noodles', 'Seasoning']),
      makeDish('Vegetable Masala Maggi', '₹50', ['Instant noodles', 'Mixed vegetables', 'Masala']),
      makeDish('Egg Maggi', '₹55', ['Instant noodles', 'Egg', 'Masala'], ['Non-vegetarian']),
      makeDish('Chilli Chicken Dry (6 pcs)', '₹170', ['Chicken', 'Capsicum', 'Onion', 'Chilli sauce'], ['Non-vegetarian']),
      makeDish('Chilli Chicken Gravy (6 pcs)', '₹199', ['Chicken', 'Capsicum', 'Onion', 'Chilli gravy'], ['Non-vegetarian']),
      makeDish('Garlic Chicken Gravy (6 pcs)', '₹199', ['Chicken', 'Garlic', 'Onion', 'Brown gravy'], ['Non-vegetarian']),
      makeDish('Lemon Chicken Gravy (6 pcs)', '₹179', ['Chicken', 'Lemon', 'Pepper', 'Gravy'], ['Non-vegetarian'])
    ]
  },
  {
    name: 'Main Course',
    image: './images/mains.jpg',
    dishes: [
      makeDish('Yellow Dal Tadka', '₹90', ['Yellow lentils', 'Cumin', 'Garlic', 'Ghee']),
      makeDish('Aloo Gobhi Adraki', '₹110', ['Potato', 'Cauliflower', 'Ginger', 'Tomato']),
      makeDish('Rajma Masala', '₹80', ['Kidney beans', 'Tomato', 'Onion', 'Garam masala']),
      makeDish('Dal Makhani', '₹100', ['Black lentils', 'Kidney beans', 'Butter', 'Cream']),
      makeDish('Kadhi Pakoda', '₹80', ['Yogurt', 'Gram flour', 'Onion pakoda', 'Curry leaves']),
      makeDish('Gobi Masala', '₹80', ['Cauliflower', 'Onion', 'Tomato', 'Spices']),
      makeDish('Jeera Aloo', '₹60', ['Potato', 'Cumin', 'Coriander', 'Chilli']),
      makeDish('Mix Veg', '₹90', ['Seasonal vegetables', 'Onion', 'Tomato', 'Spices']),
      makeDish('Veg Jalfrezi', '₹90', ['Mixed vegetables', 'Capsicum', 'Tomato', 'Ginger']),
      makeDish('Bhindi Masala', '₹80', ['Okra', 'Onion', 'Tomato', 'Spices']),
      makeDish('Chana Masala', '₹90', ['Chickpeas', 'Tomato', 'Onion', 'Amchur']),
      makeDish('Malai Kofta', '₹130', ['Paneer kofta', 'Potato', 'Cream', 'Cashew']),
      makeDish('Mushroom Masala', '₹100', ['Mushroom', 'Onion', 'Tomato', 'Cream']),
      makeDish('Kadhi Paneer', '₹130', ['Paneer', 'Yogurt', 'Gram flour', 'Spices']),
      makeDish('Kadhi Mushroom', '₹130', ['Mushroom', 'Yogurt', 'Gram flour', 'Spices']),
      makeDish('Matar Paneer', '₹110', ['Paneer', 'Green peas', 'Tomato', 'Cream']),
      makeDish('Paneer Bhurji', '₹150', ['Crumbled paneer', 'Onion', 'Tomato', 'Capsicum']),
      makeDish('Palak Paneer', '₹120', ['Paneer', 'Spinach', 'Cream', 'Garlic']),
      makeDish('Masala Soya Chaap', '₹130', ['Soya chaap', 'Onion', 'Tomato', 'Cream']),
      makeDish('Shahi Paneer', '₹130', ['Paneer', 'Cashew', 'Cream', 'Tomato']),
      makeDish('Paneer Butter Masala', '₹130', ['Paneer', 'Butter', 'Tomato', 'Cream']),
      makeDish('Paneer Lababdar', '₹120', ['Paneer', 'Tomato', 'Cashew', 'Cream']),
      makeDish('Plain Rice', '₹40', ['Basmati rice', 'Water', 'Salt']),
      makeDish('Jeera Rice', '₹70', ['Basmati rice', 'Cumin', 'Ghee']),
      makeDish('Veg Pulao', '₹75', ['Basmati rice', 'Mixed vegetables', 'Whole spices']),
      makeDish('Mix Raita', '₹50', ['Yogurt', 'Cucumber', 'Tomato', 'Roasted cumin']),
      makeDish('Onion Salad', '₹30', ['Onion', 'Lemon', 'Chaat masala']),
      makeDish('Green Salad', '₹50', ['Cucumber', 'Tomato', 'Carrot', 'Lemon'])
    ]
  },
  {
    name: 'Nonveg Main Course',
    image: './images/mains.jpg',
    dishes: [
      makeDish('Tandoori Chicken', '₹165 / ₹320', ['Chicken', 'Yogurt', 'Tandoori spices', 'Lemon'], ['Non-vegetarian']),
      makeDish('Tandoori Afghani Chicken', '₹190 / ₹350', ['Chicken', 'Cream', 'Cashew', 'White pepper'], ['Non-vegetarian']),
      makeDish('Butter Chicken', '₹210 / ₹399', ['Chicken', 'Tomato', 'Butter', 'Cream'], ['Non-vegetarian']),
      makeDish('Chicken Changezi', '₹220 / ₹399', ['Chicken', 'Yogurt', 'Tomato', 'Whole spices'], ['Non-vegetarian']),
      makeDish('Chicken Curry', '₹200 / ₹390', ['Chicken', 'Onion', 'Tomato', 'Garam masala'], ['Non-vegetarian']),
      makeDish('Chicken Do Pyaza', '₹210 / ₹399', ['Chicken', 'Onion', 'Tomato', 'Coriander'], ['Non-vegetarian']),
      makeDish('Chicken Haryali', '₹210 / ₹399', ['Chicken', 'Coriander', 'Mint', 'Yogurt'], ['Non-vegetarian']),
      makeDish('Chicken Kali Mirch', '₹215 / ₹410', ['Chicken', 'Black pepper', 'Cream', 'Onion'], ['Non-vegetarian']),
      makeDish('Chicken Kadhai', '₹220 / ₹430', ['Chicken', 'Capsicum', 'Tomato', 'Kadhai spices'], ['Non-vegetarian']),
      makeDish('Chicken Lababdar', '₹210 / ₹410', ['Chicken', 'Tomato', 'Butter', 'Cream'], ['Non-vegetarian']),
      makeDish('Chicken Masala', '₹210 / ₹399', ['Chicken', 'Onion', 'Tomato', 'Spices'], ['Non-vegetarian'])
    ]
  },
  {
    name: 'Other Delite',
    image: './images/starters.jpg',
    dishes: [
      makeDish('Amritsari Kulcha with Chole & Raita', '₹90', ['Kulcha', 'Chickpeas', 'Yogurt', 'Onion']),
      makeDish('Aloo Kulcha with Chole & Raita', '₹80', ['Aloo kulcha', 'Chickpeas', 'Yogurt', 'Coriander']),
      makeDish('Paneer Kulcha with Chole & Raita', '₹100', ['Paneer kulcha', 'Chickpeas', 'Yogurt', 'Mint']),
      makeDish('Chole Chawal', '₹50', ['Chickpeas', 'Basmati rice', 'Onion', 'Pickle']),
      makeDish('Dal Chawal', '₹50', ['Yellow lentils', 'Basmati rice', 'Ghee', 'Cumin']),
      makeDish('Rajma Chawal', '₹50', ['Kidney beans', 'Basmati rice', 'Tomato', 'Onion']),
      makeDish('Veg Haryali Kebab (6 pcs)', '₹80', ['Mixed vegetables', 'Spinach', 'Green peas', 'Gram flour']),
      makeDish('Veg Seekh Kebab (6 pcs)', '₹80', ['Mixed vegetables', 'Soya', 'Gram flour', 'Spices']),
      makeDish('Veg Biryani', '₹110', ['Basmati rice', 'Mixed vegetables', 'Saffron', 'Whole spices']),
      makeDish('Egg Biryani', '₹130', ['Basmati rice', 'Egg', 'Onion', 'Biryani spices'], ['Non-vegetarian']),
      makeDish('Chicken Biryani', '₹180', ['Basmati rice', 'Chicken', 'Saffron', 'Biryani spices'], ['Non-vegetarian']),
      makeDish('Chicken Seekh Kebab (6 pcs)', '₹180', ['Chicken mince', 'Onion', 'Coriander', 'Seekh spices'], ['Non-vegetarian']),
      makeDish('Mutton Seekh Kebab (6 pcs)', '₹220', ['Mutton mince', 'Onion', 'Coriander', 'Seekh spices'], ['Non-vegetarian'])
    ]
  },
  {
    name: 'Chinese Combos',
    image: './images/starters.jpg',
    dishes: [
      makeDish('Fried Rice, Chilli Paneer/Chicken & French Fries', '₹160 / ₹200', ['Fried rice', 'Chilli paneer or chicken', 'French fries', 'Chilli sauce']),
      makeDish('Hakka Noodles, Spring Roll (1 pc) & Momos (4 pcs)', '₹110 / ₹220', ['Hakka noodles', 'Spring roll', 'Momos', 'Soy sauce']),
      makeDish('Fried Rice, Manchurian, Noodles, Spring Roll & Manchurian', '₹100 / ₹150', ['Fried rice', 'Manchurian', 'Noodles', 'Spring roll']),
      makeDish('Noodles, Spring Roll & Manchurian', '₹130 / ₹220', ['Noodles', 'Spring roll', 'Manchurian', 'Chilli sauce'])
    ]
  },
  {
    name: 'Kathi Roll',
    image: './images/mains.jpg',
    dishes: [
      makeDish('Chicken Cheese Roll', '₹130', ['Flatbread', 'Chicken', 'Cheese', 'Onion'], ['Non-vegetarian']),
      makeDish('Chicken Roll', '₹99', ['Flatbread', 'Chicken', 'Onion', 'Mint chutney'], ['Non-vegetarian']),
      makeDish('Egg Chicken Roll', '₹119', ['Flatbread', 'Egg', 'Chicken', 'Onion'], ['Non-vegetarian']),
      makeDish('Egg Roll', '₹80', ['Flatbread', 'Egg', 'Onion', 'Green chilli'], ['Non-vegetarian']),
      makeDish('Paneer Roll', '₹70', ['Flatbread', 'Paneer', 'Onion', 'Mint chutney']),
      makeDish('Paneer Tikka Roll', '₹90', ['Flatbread', 'Paneer tikka', 'Capsicum', 'Onion']),
      makeDish('Soya Chaap Roll', '₹70', ['Flatbread', 'Soya chaap', 'Onion', 'Mint chutney']),
      makeDish('Aloo Roll', '₹60', ['Flatbread', 'Potato', 'Onion', 'Chaat masala']),
      makeDish('Veg Roll', '₹60', ['Flatbread', 'Mixed vegetables', 'Onion', 'Mint chutney'])
    ]
  },
  {
    name: 'Breads',
    image: './images/starters.jpg',
    dishes: [
      makeDish('Butter Naan', '₹30', ['Refined flour', 'Yogurt', 'Butter']),
      makeDish('Lacha Paratha', '₹30', ['Whole wheat flour', 'Ghee', 'Salt']),
      makeDish('Tandoori Naan', '₹25', ['Refined flour', 'Yogurt', 'Nigella seeds']),
      makeDish('Tandoori Butter Roti', '₹19', ['Whole wheat flour', 'Butter']),
      makeDish('Tandoori Roti', '₹15', ['Whole wheat flour', 'Water', 'Salt']),
      makeDish('Tawa Roti', '₹10', ['Whole wheat flour', 'Water', 'Salt'])
    ]
  }
];

const filters = ['All', 'Vegetarian', 'Non-vegetarian'];

// Preload category photos so page flips never flash blank.
categories.forEach((cat) => {
  const img = new Image();
  img.src = cat.image;
});

/* ─── Book & Modal DOM References ─── */
const bookFrame = document.querySelector('#book-frame');
const pageBase = document.querySelector('#page-base');
const baseFlipShadow = document.querySelector('#base-flip-shadow');
const pageLeaf = document.querySelector('#page-leaf');

// 2D Dish Detail Modal
const modalBackdrop = document.querySelector('#dish-modal-backdrop');
const modalImage = document.querySelector('#modal-image');
const modalEyebrow = document.querySelector('#modal-eyebrow');
const modalTitle = document.querySelector('#modal-title');
const modalPrice = document.querySelector('#modal-price');
const modalDesc = document.querySelector('#modal-desc');
const modalIngredients = document.querySelector('#modal-ingredients');
const modalTags = document.querySelector('#modal-tags');
const modalCloseBtn = document.querySelector('#modal-close-btn');
const modalDoneBtn = document.querySelector('#modal-done-btn');

// 3D / AR DOM References
const canvas = document.querySelector('#xr-canvas');
const gestureLayer = document.querySelector('#gesture-layer');
const arLoading = document.querySelector('#ar-loading');
const arLoadingText = document.querySelector('#ar-loading-text');
const exitBtn = document.querySelector('#exit-btn');
const dish3dOverlay = document.querySelector('#dish-3d-overlay');
const close3dBtn = document.querySelector('#close-3d-btn');
const dish3dTitle = document.querySelector('#dish-3d-title');
const dish3dPrice = document.querySelector('#dish-3d-price');
const dish3dTags = document.querySelector('#dish-3d-tags');
const dish3dDesc = document.querySelector('#dish-3d-desc');
const dish3dIngredients = document.querySelector('#dish-3d-ingredients');

/* ─── Web Audio Paper Whisper Synthesis ─── */
let audioCtx = null;
function playPaperTurnSound() {
  try {
    const AudioContextClass = window.AudioContext || window.webkitAudioContext;
    if (!AudioContextClass) return;
    if (!audioCtx) audioCtx = new AudioContextClass();
    if (audioCtx.state === 'suspended') {
      audioCtx.resume().catch(() => {});
    }

    const duration = 0.28;
    const sampleRate = audioCtx.sampleRate;
    const bufferSize = Math.floor(sampleRate * duration);
    const buffer = audioCtx.createBuffer(1, bufferSize, sampleRate);
    const channelData = buffer.getChannelData(0);

    let lastVal = 0.0;
    for (let i = 0; i < bufferSize; i++) {
      const white = Math.random() * 2 - 1;
      const brown = (lastVal + (0.022 * white)) / 1.022;
      lastVal = brown;
      const t = i / bufferSize;
      const env = Math.sin(Math.PI * t) * (1.0 - 0.45 * t);
      channelData[i] = brown * env * 3.2;
    }

    const source = audioCtx.createBufferSource();
    source.buffer = buffer;

    const filter = audioCtx.createBiquadFilter();
    filter.type = 'bandpass';
    filter.frequency.setValueAtTime(1300, audioCtx.currentTime);
    filter.frequency.exponentialRampToValueAtTime(750, audioCtx.currentTime + duration);
    filter.Q.value = 1.1;

    const gain = audioCtx.createGain();
    gain.gain.setValueAtTime(0.04, audioCtx.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.001, audioCtx.currentTime + duration);

    source.connect(filter);
    filter.connect(gain);
    gain.connect(audioCtx.destination);

    source.start();
  } catch (err) {
    // Audio is a subtle enhancement; ignore if blocked by browser policy
  }
}

/* ─── 8-Strip Kinematic Paper Mesh Setup ─── */
const NUM_STRIPS = 5;
const leafStrips = [];

const folioBackHtml = `
  <div class="folio-crest-page">
    <div class="folio-crest">
      <div class="folio-ornament">🌿 · ✦ · 🌿</div>
      <div class="folio-title">JUNIPER</div>
      <div class="folio-sub">SEASONAL KITCHEN</div>
      <div class="folio-rule"></div>
      <div class="folio-tagline">HARVEST &amp; BOTANICAL CUISINE</div>
      <div class="folio-note">A taste of the garden · Made with care</div>
      <div class="folio-est">EST. 2024 · FRESH DAILY</div>
    </div>
  </div>
`;

function initPageLeaf() {
  pageLeaf.innerHTML = '';
  leafStrips.length = 0;

  for (let k = 0; k < NUM_STRIPS; k++) {
    const strip = document.createElement('div');
    strip.className = 'leaf-strip';
    strip.dataset.strip = String(k);

    const frontFace = document.createElement('div');
    frontFace.className = 'strip-face strip-front';
    const frontInner = document.createElement('div');
    frontInner.className = 'strip-inner';
    frontInner.style.transform = `translateX(-${k * 100}%)`;
    const frontGlare = document.createElement('div');
    frontGlare.className = 'strip-glare';
    frontFace.appendChild(frontInner);
    frontFace.appendChild(frontGlare);

    const backFace = document.createElement('div');
    backFace.className = 'strip-face strip-back';
    const backInner = document.createElement('div');
    backInner.className = 'strip-inner';
    backInner.style.transform = `translateX(-${(NUM_STRIPS - 1 - k) * 100}%)`;
    const backGlare = document.createElement('div');
    backGlare.className = 'strip-glare';
    backFace.appendChild(backInner);
    backFace.appendChild(backGlare);

    strip.appendChild(frontFace);
    strip.appendChild(backFace);
    pageLeaf.appendChild(strip);

    leafStrips.push({
      el: strip,
      frontInner,
      frontGlare,
      backInner,
      backGlare,
      k
    });
  }
}

function renderLeafContent(frontHtml, backHtml = folioBackHtml) {
  for (let i = 0; i < leafStrips.length; i++) {
    leafStrips[i].frontInner.innerHTML = frontHtml;
    leafStrips[i].backInner.innerHTML = backHtml;
  }
}

/* ─── Menu Book State & Rendering ─── */
const COVER_PAGE_INDEX = 0;
const FIRST_CATEGORY_PAGE = 1;
const LAST_CATEGORY_PAGE = categories.length;
const END_PAGE_INDEX = categories.length + 1;
let activePageIndex = COVER_PAGE_INDEX;
let activeFilter = 'All';
let isSearchOpen = false;
let searchQuery = '';
let isFlipping = false;
let activeRafId = null;
let suppressClickUntil = 0;

function animatePageSwap() {
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  pageBase.classList.remove('page-swap-enter');
  void pageBase.offsetWidth;
  pageBase.classList.add('page-swap-enter');
}

function isCategoryPage(pageIdx) {
  return pageIdx >= FIRST_CATEGORY_PAGE && pageIdx <= LAST_CATEGORY_PAGE;
}

function categoryIndexForPage(pageIdx) {
  return pageIdx - FIRST_CATEGORY_PAGE;
}

function escapeHtml(value) {
  return value.replace(/[&<>"']/g, (character) => ({
    '&': '&amp;',
    '<': '&lt;',
    '>': '&gt;',
    '"': '&quot;',
    "'": '&#039;'
  }[character]));
}

function generateSpecialPageHtml(isEndPage, interactive) {
  const action = isEndPage ? -1 : 1;
  const title = isEndPage ? 'Until next harvest' : 'JUNIPER';
  const subtitle = isEndPage ? 'Thank you for dining with us' : 'Seasonal Kitchen';
  const note = isEndPage
    ? 'A thoughtful table, a seasonal plate, and a little more to discover next time.'
    : 'Harvest & botanical cuisine · Fresh daily';

  return `
    <div class="book-special-page book-special-${isEndPage ? 'end' : 'cover'}">
      <div class="book-special-frame">
        <div class="book-special-mark">${isEndPage ? '✦ · 🌿 · ✦' : '🌿 · ✦ · 🌿'}</div>
        <h1 class="book-special-title">${title}</h1>
        <p class="book-special-subtitle">${subtitle}</p>
        <div class="book-special-hindi">${isEndPage ? 'फिर मिलेंगे' : 'स्वागत है'}</div>
        <div class="book-special-rule"></div>
        <p class="book-special-note">${note}</p>
      </div>
    </div>
    <footer class="page-footer">
      <button type="button" class="page-corner-curl page-corner-curl-prev" data-turn="-1" ${interactive ? 'aria-label="Turn to previous page"' : 'tabindex="-1"'}></button>
      <button type="button" class="page-nav-btn" data-turn="-1" ${interactive ? 'aria-label="Previous page"' : 'tabindex="-1"'}>‹ Prev</button>
      <div class="page-dots-wrap">
        <span class="page-number">${isEndPage ? 'End' : 'Cover'}</span>
      </div>
      <button type="button" class="page-nav-btn" data-turn="${action}" ${interactive ? 'aria-label="Next page"' : 'tabindex="-1"'}>${isEndPage ? 'Back ›' : 'Open ›'}</button>
      <button type="button" class="page-corner-curl page-corner-curl-next" data-turn="${action}" ${interactive ? 'aria-label="Turn to next page"' : 'tabindex="-1"'}></button>
    </footer>
  `;
}

function generatePageHtml(pageIdx, filterName, interactive) {
  if (!isCategoryPage(pageIdx)) {
    return generateSpecialPageHtml(pageIdx === END_PAGE_INDEX, interactive);
  }

  const catIdx = categoryIndexForPage(pageIdx);
  const category = categories[catIdx];
  const normalizedSearch = searchQuery.trim().toLowerCase();
  const matchingDishes = category.dishes.filter((dish) => {
    const matchesFilter = filterName === 'All' || dish.tags.includes(filterName);
    const searchableText = `${dish.name} ${dish.ingredients.join(' ')}`.toLowerCase();
    return matchesFilter && (!normalizedSearch || searchableText.includes(normalizedSearch));
  });

  const tabsHtml = categories.map((cat, idx) => `
    <button
      type="button"
      class="cat-tab${idx === catIdx ? ' active' : ''}"
      data-cat-idx="${idx}"
      ${interactive ? `role="tab" aria-selected="${idx === catIdx}"` : 'tabindex="-1"'}
    >${cat.name}</button>
  `).join('');

  const filtersHtml = filters.map((name) => `
    <button
      type="button"
      class="filter-chip${filterName === name ? ' active' : ''}"
      data-filter="${name}"
      ${interactive ? `aria-pressed="${filterName === name}"` : 'tabindex="-1"'}
    >${name}</button>
  `).join('');

  const dishesHtml = matchingDishes.length
    ? matchingDishes.map((dish) => `
        <button
          type="button"
          class="dish-row${dish.model ? ' has-3d' : ''}"
          data-dish-idx="${category.dishes.indexOf(dish)}"
          ${interactive ? '' : 'tabindex="-1"'}
        >
          <div class="dish-info">
            <div class="dish-title-line">
              <span class="dish-name">${dish.name}</span>
              ${dish.model ? '<span class="badge-3d">3D AR ✦</span>' : ''}
            </div>
            <p class="dish-desc">${dish.description}</p>
          </div>
          <div class="dish-right">
            <span class="dish-price">${dish.price}</span>
            <span class="dish-hint">${dish.model ? 'View AR →' : 'Details ›'}</span>
          </div>
        </button>
      `).join('')
    : `
      <div class="empty-state">
        <h3>No matching dishes here</h3>
        <p>${normalizedSearch ? `No dishes match “${escapeHtml(searchQuery.trim())}”.` : 'Swipe or tap another page, or select "All" above.'}</p>
      </div>
    `;

  const dotsHtml = categories.map((_, idx) => `
    <span class="page-dot${idx === catIdx ? ' active' : ''}"></span>
  `).join('');

  return `
    <div class="page-index-bar">
      <span class="section-bar-label">Menu sections</span>
      <div class="page-tabs-scroll" ${interactive ? 'role="tablist" aria-label="Menu sections"' : ''}>
        ${tabsHtml}
      </div>
      <span class="section-more-hint" aria-hidden="true">More <strong>›</strong></span>
      <button
        type="button"
        class="menu-search-btn${isSearchOpen ? ' active' : ''}"
        data-search-toggle
        aria-label="${isSearchOpen ? 'Close menu search' : 'Search menu'}"
        ${interactive ? '' : 'tabindex="-1"'}
        aria-expanded="${isSearchOpen}"
      >
        <svg viewBox="0 0 24 24" aria-hidden="true">
          <circle cx="10.8" cy="10.8" r="6.3"></circle>
          <path d="m16 16 4.2 4.2"></path>
        </svg>
      </button>
    </div>
    ${isSearchOpen ? `
      <div class="menu-search-panel">
        <label class="sr-only" for="menu-search-input">Search dishes</label>
        <svg class="search-panel-icon" viewBox="0 0 24 24" aria-hidden="true">
          <circle cx="10.8" cy="10.8" r="6.3"></circle>
          <path d="m16 16 4.2 4.2"></path>
        </svg>
        <input id="menu-search-input" data-menu-search-input type="search" value="${escapeHtml(searchQuery)}" placeholder="Search dishes or ingredients" autocomplete="off">
        ${searchQuery ? '<button type="button" class="search-clear-btn" data-search-clear aria-label="Clear search">×</button>' : ''}
      </div>
    ` : ''}
    <div class="page-hero">
      <img src="${category.image}" alt="${category.name} at Juniper Seasonal Kitchen">
      <div class="page-hero-scrim">
        <div class="hero-eyebrow">Juniper · Seasonal Kitchen</div>
        <h1 class="hero-category">${category.name}</h1>
      </div>
    </div>
    <div class="page-header-row">
      <p class="page-tagline">Today at Juniper. Made with care.</p>
      <div class="filter-row" ${interactive ? 'role="group" aria-label="Dietary filters"' : ''}>
        ${filtersHtml}
      </div>
    </div>
    <div class="dish-list">
      ${dishesHtml}
    </div>
    <footer class="page-footer">
      <button type="button" class="page-corner-curl page-corner-curl-prev" data-turn="-1" ${interactive ? 'aria-label="Turn to previous page"' : 'tabindex="-1"'}></button>
      <button type="button" class="page-nav-btn" data-turn="-1" ${interactive ? 'aria-label="Previous page"' : 'tabindex="-1"'}>‹ Prev</button>
      <div class="page-dots-wrap">
        <div class="page-dots">${dotsHtml}</div>
        <span class="page-number">Page ${catIdx + 1} of ${categories.length}</span>
      </div>
      <button type="button" class="page-nav-btn" data-turn="1" ${interactive ? 'aria-label="Next page"' : 'tabindex="-1"'}>Next ›</button>
      <button type="button" class="page-corner-curl page-corner-curl-next" data-turn="1" ${interactive ? 'aria-label="Turn to next page"' : 'tabindex="-1"'}></button>
    </footer>
  `;
}

function renderPageInto(container, catIdx, filterName, interactive, animate = true) {
  const category = isCategoryPage(catIdx) ? categories[categoryIndexForPage(catIdx)] : null;
  container.innerHTML = generatePageHtml(catIdx, filterName, interactive);

  if (!interactive) return;
  if (animate) animatePageSwap();

  const searchToggle = container.querySelector('[data-search-toggle]');
  searchToggle?.addEventListener('click', () => {
    isSearchOpen = !isSearchOpen;
    renderPageInto(pageBase, activePageIndex, activeFilter, true);
    if (isSearchOpen) {
      pageBase.querySelector('[data-menu-search-input]')?.focus();
    }
  });

  const searchInput = container.querySelector('[data-menu-search-input]');
  searchInput?.addEventListener('input', () => {
    searchQuery = searchInput.value;
    const cursorPosition = searchInput.selectionStart || searchQuery.length;
    renderPageInto(pageBase, activePageIndex, activeFilter, true, false);
    const nextInput = pageBase.querySelector('[data-menu-search-input]');
    nextInput?.focus();
    nextInput?.setSelectionRange(cursorPosition, cursorPosition);
  });

  container.querySelector('[data-search-clear]')?.addEventListener('click', () => {
    searchQuery = '';
    renderPageInto(pageBase, activePageIndex, activeFilter, true);
    pageBase.querySelector('[data-menu-search-input]')?.focus();
  });

  container.querySelectorAll('[data-cat-idx]').forEach((btn) => {
    btn.addEventListener('click', () => {
      if (performance.now() < suppressClickUntil || isFlipping) return;
      const targetIdx = FIRST_CATEGORY_PAGE + Number(btn.dataset.catIdx);
      if (targetIdx !== activePageIndex) {
        flipToCategory(targetIdx, targetIdx > activePageIndex ? 1 : -1);
      }
    });
  });

  container.querySelectorAll('[data-filter]').forEach((btn) => {
    btn.addEventListener('click', () => {
      if (performance.now() < suppressClickUntil || isFlipping) return;
      const nextFilter = btn.dataset.filter;
      if (nextFilter !== activeFilter) {
        activeFilter = nextFilter;
        renderPageInto(pageBase, activePageIndex, activeFilter, true);
      }
    });
  });

  container.querySelectorAll('[data-dish-idx]').forEach((btn) => {
    btn.addEventListener('click', () => {
      if (performance.now() < suppressClickUntil || isFlipping) return;
      const dish = category && category.dishes[Number(btn.dataset.dishIdx)];
      if (!dish) return;
      if (dish.model) {
        openDishAR(dish);
      } else {
        openDishModal(dish, category);
      }
    });
  });

  container.querySelectorAll('[data-turn]').forEach((btn) => {
    btn.addEventListener('click', () => {
      if (performance.now() < suppressClickUntil || isFlipping) return;
      const dir = Number(btn.dataset.turn);
      flipToCategory(activePageIndex + dir, dir);
    });
  });
}

/* ─── Kinematic Curled Paper Simulation Math ─── */
function updateStripGlare(frontGlare, backGlare, angle) {
  if (angle > -90) {
    if (angle < -16 && angle > -85) {
      const t = (angle - -16) / -69;
      const highlight = Math.sin(t * Math.PI);
      frontGlare.style.opacity = (highlight * 0.44).toFixed(3);
      frontGlare.style.background = `linear-gradient(90deg, 
        rgba(255, 255, 255, 0.0) 0%, 
        rgba(255, 248, 225, 0.40) 42%, 
        rgba(255, 255, 255, 0.14) 70%, 
        rgba(15, 28, 22, 0.28) 100%)`;
    } else {
      frontGlare.style.opacity = '0';
    }
    backGlare.style.opacity = '0';
  } else {
    const backAngle = angle + 180;
    if (backAngle < 85 && backAngle > 16) {
      const t = (backAngle - 16) / 69;
      const highlight = Math.sin(t * Math.PI);
      backGlare.style.opacity = (highlight * 0.42).toFixed(3);
      backGlare.style.background = `linear-gradient(90deg, 
        rgba(15, 28, 22, 0.26) 0%, 
        rgba(255, 248, 225, 0.38) 55%, 
        rgba(255, 255, 255, 0.0) 100%)`;
    } else {
      backGlare.style.opacity = '0';
    }
    frontGlare.style.opacity = '0';
  }
}

function updateBaseShadow(p, direction) {
  if (p <= 0.01 || p >= 0.99) {
    baseFlipShadow.style.opacity = '0';
    return;
  }
  const opacity = (Math.sin(Math.PI * p) * 0.54).toFixed(3);
  baseFlipShadow.style.opacity = opacity;

  if (direction === 1) {
    const shadowCenter = Math.max(0, Math.min(100, 100 - p * 115));
    baseFlipShadow.style.background = `linear-gradient(to right, 
      transparent ${Math.max(0, shadowCenter - 28)}%, 
      rgba(15, 28, 22, 0.46) ${shadowCenter}%, 
      rgba(15, 28, 22, 0.12) ${shadowCenter + 18}%, 
      transparent ${shadowCenter + 32}%)`;
  } else {
    const shadowCenter = Math.max(0, Math.min(100, p * 115));
    baseFlipShadow.style.background = `linear-gradient(to left, 
      transparent ${Math.max(0, shadowCenter - 28)}%, 
      rgba(15, 28, 22, 0.46) ${shadowCenter}%, 
      rgba(15, 28, 22, 0.12) ${shadowCenter + 18}%, 
      transparent ${shadowCenter + 32}%)`;
  }
}

function applyFlipProgress(progress, direction, cardWidth) {
  const p = Math.max(0, Math.min(1, progress));
  const w = cardWidth / NUM_STRIPS;

  let spineAngle;
  const stripDeltas = [];
  let rotZ;
  let elevZ;

  if (direction === 1) {
    // Forward flip (peels from right to left)
    const spineT = Math.pow(p, 1.15);
    spineAngle = -180.0 * ((1.0 - Math.cos(Math.PI * spineT)) / 2.0);

    const curlPeak = Math.sin(Math.PI * Math.pow(p, 0.82));
    const totalCurl = curlPeak * 44.0;

    const wavePos = 0.85 - 0.70 * p;
    for (let i = 1; i < NUM_STRIPS; i++) {
      const pos = i / (NUM_STRIPS - 1.0);
      const dist = Math.abs(pos - wavePos);
      const weight = Math.exp(-(dist * dist) / 0.13);
      stripDeltas.push(-(totalCurl / 3.8) * weight);
    }

    rotZ = -4.8 * Math.sin(Math.PI * p) * (1.0 - 0.45 * p);
    elevZ = 40.0 * Math.sin(Math.PI * p);
  } else {
    // Backward flip (sweeps from left to right)
    const invP = 1.0 - p;
    const spineT = Math.pow(invP, 1.15);
    spineAngle = -180.0 * ((1.0 - Math.cos(Math.PI * spineT)) / 2.0);

    const curlPeak = Math.sin(Math.PI * Math.pow(invP, 0.82));
    const totalCurl = curlPeak * 44.0;

    const wavePos = 0.15 + 0.70 * p;
    for (let i = 1; i < NUM_STRIPS; i++) {
      const pos = i / (NUM_STRIPS - 1.0);
      const dist = Math.abs(pos - wavePos);
      const weight = Math.exp(-(dist * dist) / 0.13);
      stripDeltas.push(-(totalCurl / 3.8) * weight);
    }

    rotZ = 4.8 * Math.sin(Math.PI * invP) * (1.0 - 0.45 * invP);
    elevZ = 40.0 * Math.sin(Math.PI * invP);
  }

  let x = 0.0;
  let z = elevZ;
  let curAngle = spineAngle;

  for (let k = 0; k < NUM_STRIPS; k++) {
    const stripData = leafStrips[k];
    if (!stripData) continue;

    const stripRotZ = rotZ * (k / (NUM_STRIPS - 1.0));
    stripData.el.style.transform = `translate3d(${x.toFixed(2)}px, 0px, ${z.toFixed(2)}px) rotateY(${curAngle.toFixed(2)}deg) rotateZ(${stripRotZ.toFixed(2)}deg)`;

    updateStripGlare(stripData.frontGlare, stripData.backGlare, curAngle);

    const rad = curAngle * (Math.PI / 180.0);
    x += w * Math.cos(rad);
    z += -w * Math.sin(rad);
    if (k < stripDeltas.length) {
      curAngle += stripDeltas[k];
    }
  }

  updateBaseShadow(p, direction);
}

function easeFlip(t) {
  return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
}

function prepareFlipLeaf(currentIdx, targetIdx, direction) {
  if (activeRafId) {
    cancelAnimationFrame(activeRafId);
    activeRafId = null;
  }
  isFlipping = true;

  if (direction > 0) {
    const frontHtml = generatePageHtml(currentIdx, activeFilter, false);
    renderLeafContent(frontHtml, folioBackHtml);
    renderPageInto(pageBase, targetIdx, activeFilter, false);
  } else {
    const frontHtml = generatePageHtml(targetIdx, activeFilter, false);
    renderLeafContent(frontHtml, folioBackHtml);
    renderPageInto(pageBase, currentIdx, activeFilter, false);
  }
  pageLeaf.style.display = 'block';
}

function flipToCategory(targetIdx, direction, onComplete) {
  const nextIdx = Math.max(COVER_PAGE_INDEX, Math.min(END_PAGE_INDEX, targetIdx));
  if (nextIdx === activePageIndex && !isFlipping) return;
  if (isFlipping) return;

  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (reducedMotion) {
    activePageIndex = nextIdx;
    renderPageInto(pageBase, activePageIndex, activeFilter, true, false);
    if (onComplete) onComplete();
    return;
  }

  prepareFlipLeaf(activePageIndex, nextIdx, direction);
  playPaperTurnSound();

  activePageIndex = nextIdx;
  const frameRect = bookFrame.getBoundingClientRect();
  const cardWidth = frameRect.width || 400;

  const duration = 760;
  const startTime = performance.now();

  function step(now) {
    const elapsed = now - startTime;
    const rawProgress = Math.min(1, elapsed / duration);
    const progress = easeFlip(rawProgress);

    applyFlipProgress(progress, direction, cardWidth);

    if (rawProgress < 1) {
      activeRafId = requestAnimationFrame(step);
    } else {
      renderPageInto(pageBase, activePageIndex, activeFilter, true, false);
      pageLeaf.style.display = 'none';
      baseFlipShadow.style.opacity = '0';
      isFlipping = false;
      activeRafId = null;
      if (onComplete) onComplete();
    }
  }

  activeRafId = requestAnimationFrame(step);
}

function finishDragFlip(currentProgress, shouldComplete, direction, targetIdx, cardWidth) {
  isFlipping = true;
  const startProgress = currentProgress;
  const targetProgress = shouldComplete ? 1.0 : 0.0;
  const delta = Math.abs(targetProgress - startProgress);
  const duration = Math.max(160, delta * 520);
  const startTime = performance.now();

  function step(now) {
    const elapsed = now - startTime;
    const rawT = Math.min(1, elapsed / duration);
    const easedT = 1 - Math.pow(1 - rawT, 3);
    const p = startProgress + (targetProgress - startProgress) * easedT;

    applyFlipProgress(p, direction, cardWidth);

    if (rawT < 1) {
      activeRafId = requestAnimationFrame(step);
    } else {
      if (shouldComplete) {
        activePageIndex = targetIdx;
      }
      renderPageInto(pageBase, activePageIndex, activeFilter, true, false);
      pageLeaf.style.display = 'none';
      baseFlipShadow.style.opacity = '0';
      isFlipping = false;
      activeRafId = null;
    }
  }

  activeRafId = requestAnimationFrame(step);
}

/* ─── Interactive Book Touch & Pointer Gestures ─── */
let dragSession = null;

bookFrame.addEventListener('pointerdown', (event) => {
  if (isFlipping) return;
  if (event.button && event.button !== 0) return;
  const rect = bookFrame.getBoundingClientRect();
  dragSession = {
    pointerId: event.pointerId,
    startX: event.clientX,
    startY: event.clientY,
    startTime: performance.now(),
    isDragging: false,
    direction: 0,
    targetIdx: 0,
    width: rect.width || 400,
    currentProgress: 0
  };
});

window.addEventListener('pointermove', (event) => {
  if (!dragSession || dragSession.pointerId !== event.pointerId) return;
  const dx = event.clientX - dragSession.startX;
  const dy = event.clientY - dragSession.startY;

  if (!dragSession.isDragging) {
    if (Math.abs(dx) > 12 && Math.abs(dx) > Math.abs(dy) * 1.25) {
      const dir = dx < 0 ? 1 : -1;
      const targetIdx = Math.max(COVER_PAGE_INDEX, Math.min(END_PAGE_INDEX, activePageIndex + dir));
      if (targetIdx === activePageIndex) {
        dragSession = null;
        return;
      }
      dragSession.isDragging = true;
      dragSession.direction = dir;
      dragSession.targetIdx = targetIdx;

      try {
        bookFrame.setPointerCapture(event.pointerId);
      } catch (e) {}

      prepareFlipLeaf(activePageIndex, targetIdx, dir);
      playPaperTurnSound();
    } else if (Math.abs(dy) > 16) {
      dragSession = null;
      return;
    }
  }

  if (dragSession && dragSession.isDragging) {
    const dir = dragSession.direction;
    const progress = dir === 1
      ? Math.max(0, Math.min(1, -dx / (dragSession.width * 0.88)))
      : Math.max(0, Math.min(1, dx / (dragSession.width * 0.88)));

    applyFlipProgress(progress, dir, dragSession.width);
    dragSession.currentProgress = progress;
  }
});

function endBookDrag(event) {
  if (!dragSession || dragSession.pointerId !== event.pointerId) return;

  if (dragSession.isDragging) {
    suppressClickUntil = performance.now() + 250;
    const progress = dragSession.currentProgress || 0;
    const elapsed = performance.now() - dragSession.startTime;
    const totalDx = Math.abs(event.clientX - dragSession.startX);
    const velocity = totalDx / Math.max(1, elapsed);

    const shouldComplete = progress > 0.32 || velocity > 0.35;
    finishDragFlip(progress, shouldComplete, dragSession.direction, dragSession.targetIdx, dragSession.width);
  }

  dragSession = null;
}

window.addEventListener('pointerup', endBookDrag);
window.addEventListener('pointercancel', endBookDrag);

/* ─── 2D Dish Modal Controls ─── */
function openDishModal(dish, category) {
  modalImage.src = category.image;
  modalImage.alt = `${dish.name} — ${category.name}`;
  modalEyebrow.textContent = `${category.name.toUpperCase()} · CHEF'S SELECTION`;
  modalTitle.textContent = dish.name;
  modalPrice.textContent = dish.price;
  modalDesc.textContent = dish.description;
  modalIngredients.textContent = `Ingredients: ${dish.ingredients.join(' · ')}`;
  modalTags.innerHTML = dish.tags
    .map((tag) => `<span class="modal-tag">${tag}</span>`)
    .join('');

  modalBackdrop.classList.add('open');
  modalBackdrop.setAttribute('aria-hidden', 'false');
}

function closeDishModal() {
  modalBackdrop.classList.remove('open');
  modalBackdrop.setAttribute('aria-hidden', 'true');
}

modalCloseBtn.addEventListener('click', closeDishModal);
modalDoneBtn.addEventListener('click', closeDishModal);
modalBackdrop.addEventListener('click', (event) => {
  if (event.target === modalBackdrop) closeDishModal();
});

window.addEventListener('keydown', (event) => {
  if (event.key === 'Escape') {
    if (modalBackdrop.classList.contains('open')) closeDishModal();
    else if (activeDish) closeDishAR();
  } else if (!activeDish && !modalBackdrop.classList.contains('open')) {
    if (event.key === 'ArrowRight') flipToCategory(activePageIndex + 1, 1);
    else if (event.key === 'ArrowLeft') flipToCategory(activePageIndex - 1, -1);
  }
});

/* ─── Three.js & WebXR 3D Dish Viewer ─── */
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(70, window.innerWidth / window.innerHeight, 0.01, 20);
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true, powerPreference: 'high-performance' });
renderer.xr.enabled = true;
renderer.xr.setReferenceSpaceType('local');
renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.5));
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.setClearColor(0x000000, 0);

scene.add(new THREE.HemisphereLight(0xfff6ea, 0x5a6350, 2.2));
const keyLight = new THREE.DirectionalLight(0xfff3e6, 2.0);
keyLight.position.set(-1, 2.5, 3);
scene.add(keyLight);

const fillLight = new THREE.DirectionalLight(0xdbe7dd, 1.2);
fillLight.position.set(2, -0.5, 2);
scene.add(fillLight);

const rimLight = new THREE.DirectionalLight(0xffeedb, 0.9);
rimLight.position.set(0, 3, -1);
scene.add(rimLight);

const dishRig = new THREE.Group();
scene.add(dishRig);

const rigLight = new THREE.DirectionalLight(0xfff5ea, 1.6);
rigLight.position.set(0.6, 1.8, 2.0);
dishRig.add(rigLight);

// Soft pedestal contact shadow underneath the 3D dish
const shadowCanvas = document.createElement('canvas');
shadowCanvas.width = 128;
shadowCanvas.height = 128;
const sCtx = shadowCanvas.getContext('2d');
const sGrad = sCtx.createRadialGradient(64, 64, 8, 64, 64, 60);
sGrad.addColorStop(0, 'rgba(0, 0, 0, 0.52)');
sGrad.addColorStop(0.5, 'rgba(0, 0, 0, 0.22)');
sGrad.addColorStop(1, 'rgba(0, 0, 0, 0)');
sCtx.fillStyle = sGrad;
sCtx.fillRect(0, 0, 128, 128);

const dishFloorShadow = new THREE.Mesh(
  new THREE.PlaneGeometry(0.25, 0.25),
  new THREE.MeshBasicMaterial({
    map: new THREE.CanvasTexture(shadowCanvas),
    transparent: true,
    depthWrite: false,
    opacity: 0
  })
);
dishFloorShadow.rotation.x = -Math.PI / 2;
dishFloorShadow.position.set(0, -0.07, 0);
dishFloorShadow.visible = false;
dishRig.add(dishFloorShadow);

const gltfLoader = new GLTFLoader();
const modelCache = new Map();
const viewerPosition = new THREE.Vector3();
const viewerRotation = new THREE.Quaternion();
const dishOffset = new THREE.Vector3(0, 0.02, -0.58);

let activeSession = null;
let isPreview3D = false;
let activeDish = null;
let activeModelEntry = null;
let modelAnim = null;
let userZoomFactor = 1;
const BASE_ROT_X = 0.30;
let dragActive = false;
let dragStart = null;
let dragRotX = BASE_ROT_X;
let dragRotY = 0;

function setLoadingVisible(visible, text = 'Loading 3D dish…') {
  if (!arLoading) return;
  if (arLoadingText) arLoadingText.textContent = text;
  arLoading.classList.toggle('visible', visible);
}

function loadDishModel(modelUrl) {
  if (modelCache.has(modelUrl)) {
    return modelCache.get(modelUrl);
  }

  const promise = new Promise((resolve, reject) => {
    gltfLoader.load(
      modelUrl,
      (gltf) => {
        const root = gltf.scene;
        root.traverse((child) => {
          if (child.isMesh && child.material) {
            const tex = child.material.emissiveMap || child.material.map;
            if (tex) {
              tex.colorSpace = THREE.SRGBColorSpace;
              child.material.map = tex;
              child.material.color.setHex(0xffffff);
              child.material.emissive.setHex(0x181818);
              child.material.emissiveMap = tex;
              child.material.roughness = 0.78;
              child.material.metalness = 0.04;
              child.material.needsUpdate = true;
            }
          }
        });

        const box = new THREE.Box3().setFromObject(root);
        const center = new THREE.Vector3();
        const size = new THREE.Vector3();
        box.getCenter(center);
        box.getSize(size);
        root.position.set(-center.x, -center.y, -center.z);

        const group = new THREE.Group();
        group.add(root);

        const maxDim = Math.max(size.x, size.y, size.z) || 1;
        const targetScale = 0.18 / maxDim;
        group.scale.setScalar(0.0001);
        group.position.set(0, 0.03, 0);
        group.rotation.x = BASE_ROT_X;
        group.visible = false;

        dishRig.add(group);
        resolve({ group, targetScale });
      },
      (xhr) => {
        if (activeDish && activeDish.model === modelUrl && xhr.lengthComputable) {
          const pct = Math.min(99, Math.round((xhr.loaded / xhr.total) * 100));
          setLoadingVisible(true, `Loading 3D dish… ${pct}%`);
        }
      },
      (err) => {
        modelCache.delete(modelUrl);
        reject(err);
      }
    );
  });

  modelCache.set(modelUrl, promise);
  return promise;
}

function preloadModels() {
  categories.forEach((cat) => {
    cat.dishes.forEach((dish) => {
      if (dish.model) loadDishModel(dish.model).catch(() => {});
    });
  });
}

function populate3DOverlay(dish) {
  dish3dTitle.textContent = dish.name;
  dish3dPrice.textContent = dish.price;
  dish3dDesc.textContent = dish.description;
  dish3dIngredients.textContent = `Ingredients: ${dish.ingredients.join(' · ')}`;
  dish3dTags.innerHTML = dish.tags.map((t) => `<span class="tag">${t}</span>`).join('');
  dish3dOverlay.classList.add('active');
  dish3dOverlay.setAttribute('aria-hidden', 'false');
}

function revealModel(entry) {
  if (!activeDish) return;
  activeModelEntry = entry;
  userZoomFactor = 1;
  dragRotX = BASE_ROT_X;
  dragRotY = 0;

  entry.group.position.set(0, 0.03, 0);
  entry.group.rotation.set(dragRotX, dragRotY, 0);
  entry.group.scale.setScalar(0.0001);
  entry.group.visible = true;

  dishFloorShadow.visible = true;
  dishFloorShadow.scale.setScalar(0.01);

  setLoadingVisible(false);
  modelAnim = {
    mode: 'opening',
    startedAt: performance.now(),
    duration: 500
  };
}

function openDishAR(dish) {
  if (activeDish) return;
  activeDish = dish;
  renderer.setAnimationLoop(renderDishFrame);
  closeDishModal();
  populate3DOverlay(dish);
  setLoadingVisible(true, 'Starting AR view…');

  // Call requestSession synchronously inside the click event to keep transient user activation.
  const xrPromise = (window.isSecureContext && navigator.xr)
    ? navigator.xr.requestSession('immersive-ar', {
        optionalFeatures: ['dom-overlay'],
        domOverlay: { root: document.body }
      }).catch((err) => {
        console.warn('WebXR not available or cancelled, using 3D preview:', err);
        return null;
      })
    : Promise.resolve(null);

  const modelPromise = loadDishModel(dish.model);

  xrPromise.then(async (session) => {
    if (!activeDish) {
      if (session) session.end().catch(() => {});
      return;
    }

    if (session) {
      activeSession = session;
      await renderer.xr.setSession(activeSession);
      document.body.classList.add('xr-active');
    } else {
      isPreview3D = true;
      document.body.classList.add('xr-active', 'preview-3d');
      camera.aspect = window.innerWidth / window.innerHeight;
      camera.updateProjectionMatrix();
      renderer.setSize(window.innerWidth, window.innerHeight);
      camera.position.set(0, 0, 0.56);
      camera.lookAt(0, 0, 0);
      dishRig.position.set(0, 0, 0);
      dishRig.quaternion.identity();
    }

    setLoadingVisible(true, 'Loading 3D dish…');
    try {
      const entry = await modelPromise;
      if (activeDish === dish) {
        revealModel(entry);
      }
    } catch (err) {
      console.error('Failed to load 3D model:', err);
      setLoadingVisible(true, 'Could not load 3D model. Tap Close to return.');
    }
  });
}

function cleanupDishViewer() {
  activeDish = null;
  activeSession = null;
  isPreview3D = false;
  renderer.setAnimationLoop(null);
  dragActive = false;
  dragStart = null;
  modelAnim = null;

  if (activeModelEntry) {
    activeModelEntry.group.visible = false;
    activeModelEntry = null;
  }
  dishFloorShadow.visible = false;
  setLoadingVisible(false);

  dish3dOverlay.classList.remove('active');
  dish3dOverlay.setAttribute('aria-hidden', 'true');
  document.body.classList.remove('xr-active', 'preview-3d');
}

function closeDishAR() {
  if (activeSession) {
    const sess = activeSession;
    activeSession = null;
    sess.end().catch(() => cleanupDishViewer());
  } else {
    cleanupDishViewer();
  }
}

renderer.xr.addEventListener('sessionend', cleanupDishViewer);

function easeInOutCubic(t) {
  return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
}

function easeOutBack(t) {
  const c1 = 1.70158;
  const c3 = c1 + 1;
  return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2);
}

function updateDishAnimation(time) {
  if (!activeModelEntry || !activeModelEntry.group.visible) return;
  const { group, targetScale } = activeModelEntry;

  if (modelAnim) {
    const elapsed = time - modelAnim.startedAt;
    const progress = Math.min(elapsed / modelAnim.duration, 1);

    if (modelAnim.mode === 'opening') {
      const s = easeOutBack(progress) * targetScale * userZoomFactor;
      group.scale.setScalar(Math.max(s, 0.0001));
      dishFloorShadow.scale.setScalar(Math.max(easeOutBack(progress) * userZoomFactor, 0.01));
      dishFloorShadow.material.opacity = 0.5 * progress;
      if (progress >= 1) modelAnim = null;
    } else if (modelAnim.mode === 'closing') {
      const s = (1 - easeInOutCubic(progress)) * targetScale * userZoomFactor;
      group.scale.setScalar(Math.max(s, 0.0001));
      dishFloorShadow.scale.setScalar(Math.max((1 - progress) * userZoomFactor, 0.01));
      dishFloorShadow.material.opacity = 0.5 * (1 - progress);
      if (progress >= 1) {
        group.visible = false;
        dishFloorShadow.visible = false;
        modelAnim = null;
      }
    }
  }

  if (!dragActive && !modelAnim) {
    dragRotY += 0.01;
    group.rotation.y = dragRotY;
    group.position.y = 0.03 + Math.sin(time * 0.002) * 0.003;
  }
}

function renderDishFrame(_, frame) {
  const session = renderer.xr.getSession();
  if (!session && !isPreview3D) return;

  if (session && frame) {
    const viewerPose = frame.getViewerPose(renderer.xr.getReferenceSpace());
    if (viewerPose) {
      viewerPosition.set(
        viewerPose.transform.position.x,
        viewerPose.transform.position.y,
        viewerPose.transform.position.z
      );
      viewerRotation.set(
        viewerPose.transform.orientation.x,
        viewerPose.transform.orientation.y,
        viewerPose.transform.orientation.z,
        viewerPose.transform.orientation.w
      );
      dishRig.position.copy(dishOffset).applyQuaternion(viewerRotation).add(viewerPosition);
      dishRig.quaternion.copy(viewerRotation);
    }
  }

  updateDishAnimation(performance.now());
  renderer.render(scene, camera);
}

exitBtn.addEventListener('click', closeDishAR);
close3dBtn.addEventListener('click', closeDishAR);

window.addEventListener('resize', () => {
  if (isPreview3D) {
    camera.aspect = window.innerWidth / window.innerHeight;
    camera.updateProjectionMatrix();
    renderer.setSize(window.innerWidth, window.innerHeight);
  }
});

/* ─── Pointer, Pinch & Wheel Controls for 3D Dish ─── */
const pointers = new Map();
let pinchDistance = 0;
let pinchStartZoom = 1;
const distance = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);

function setDishZoom(nextZoom) {
  userZoomFactor = THREE.MathUtils.clamp(nextZoom, 0.6, 2.0);
  if (activeModelEntry && !modelAnim) {
    activeModelEntry.group.scale.setScalar(activeModelEntry.targetScale * userZoomFactor);
    dishFloorShadow.scale.setScalar(userZoomFactor);
  }
}

gestureLayer.addEventListener('pointerdown', (event) => {
  if (!activeModelEntry) return;
  event.preventDefault();
  gestureLayer.setPointerCapture(event.pointerId);
  pointers.set(event.pointerId, { x: event.clientX, y: event.clientY });

  if (pointers.size === 1) {
    dragActive = true;
    dragStart = { x: event.clientX, y: event.clientY, rotX: dragRotX, rotY: dragRotY };
  } else if (pointers.size === 2) {
    const [a, b] = [...pointers.values()];
    pinchDistance = distance(a, b);
    pinchStartZoom = userZoomFactor;
    dragActive = false;
  }
});

gestureLayer.addEventListener('pointermove', (event) => {
  if (!pointers.has(event.pointerId) || !activeModelEntry) return;
  event.preventDefault();
  pointers.set(event.pointerId, { x: event.clientX, y: event.clientY });

  if (pointers.size >= 2 && pinchDistance > 0) {
    const [a, b] = [...pointers.values()];
    setDishZoom((pinchStartZoom * distance(a, b)) / pinchDistance);
    return;
  }

  if (pointers.size === 1 && dragActive && dragStart) {
    const dx = event.clientX - dragStart.x;
    const dy = event.clientY - dragStart.y;
    dragRotY = dragStart.rotY + dx * 0.014;
    dragRotX = THREE.MathUtils.clamp(dragStart.rotX + dy * 0.014, -0.65, 1.15);
    activeModelEntry.group.rotation.y = dragRotY;
    activeModelEntry.group.rotation.x = dragRotX;
  }
});

function endPointer(event) {
  if (!pointers.has(event.pointerId)) return;
  pointers.delete(event.pointerId);
  if (pointers.size < 2) pinchDistance = 0;
  if (pointers.size === 0) {
    dragActive = false;
    dragStart = null;
  }
}

gestureLayer.addEventListener('pointerup', endPointer);
gestureLayer.addEventListener('pointercancel', endPointer);
gestureLayer.addEventListener('wheel', (event) => {
  if (!isPreview3D || !activeModelEntry) return;
  event.preventDefault();
  setDishZoom(userZoomFactor * (1 - event.deltaY * 0.001));
}, { passive: false });

/* ─── Initialize Menu Book ─── */
initPageLeaf();
renderPageInto(pageBase, activePageIndex, activeFilter, true);
const scheduleIdleWork = window.requestIdleCallback || ((callback) => window.setTimeout(callback, 1200));
scheduleIdleWork(preloadModels);
