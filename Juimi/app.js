// ===== APP.JS — Jui & Modak Our Story =====

(function () {
  'use strict';

  // ===== DOM Elements =====
  const $ = (sel) => document.querySelector(sel);
  const $$ = (sel) => document.querySelectorAll(sel);

  const landing = $('#landing');
  const enterBtn = $('#enterBtn');
  const app = $('#app');
  const calHome = $('#calHome');
  const calBody = $('#calBody');
  const openChatBtn = $('#openChatBtn');
  const backToCalBtn = $('#backToCalBtn');
  const navCalBtn = $('#navCalBtn');
  const navSpecialBtn = $('#navSpecialBtn');

  // Password gate elements
  const pwGate = $('#pwGate');
  const pwInput = $('#pwInput');
  const pwSubmit = $('#pwSubmit');
  const pwError = $('#pwError');
  const CORRECT_PASSWORD = window.APP_CONFIG ? window.APP_CONFIG.PASSWORD.toLowerCase() : 'secret';
  let isUnlocked = false;
  const sidebar = $('#sidebar');
  const sidebarClose = $('#sidebarClose');
  const menuBtn = $('#menuBtn');
  const dateList = $('#dateList');
  const dateCount = $('#dateCount');
  const searchInput = $('#searchInput');
  const chatTitle = $('#chatTitle');
  const chatSubtitle = $('#chatSubtitle');
  const emptyState = $('#emptyState');
  const messagesContainer = $('#messagesContainer');
  const messagesEl = $('#messages');
  const loadingOverlay = $('#loadingOverlay');
  const sidebarStats = $('#sidebarStats');
  const heartsBg = $('#heartsBg');
  const letterBtn = $('#letterBtn');
  const letterBackdrop = $('#letterBackdrop');
  const letterBody = $('#letterBody');
  const letterClose = $('#letterClose');
  const letterSign = $('#letterSign');

  const specialDaysWrap = $('#specialDaysWrap');
  const specialDaysContainer = $('#specialDaysContainer');
  const specialNoteBackdrop = $('#specialNoteBackdrop');
  const specialNoteClose = $('#specialNoteClose');
  const specialNoteIcon = $('#specialNoteIcon');
  const specialNoteTitle = $('#specialNoteTitle');
  const specialNoteDate = $('#specialNoteDate');
  const specialNoteBody = $('#specialNoteBody');

  // ===== Special Days Data =====
  const SPECIAL_DAYS = [
    {
      title: "First Meeting",
      date: "01/01/2026",
      icon: "✨",
      note: "Do you remember the first time our eyes met? Time seemed to stop for just a second. I didn't know it then, but my life was about to change beautifully."
    },
    {
      title: "Our First Trip",
      date: "14/02/2026",
      icon: "🏖️",
      note: "Getting away from the world just to be with you. The laughs we shared and the memories we made are etched in my heart forever. I wouldn't trade those days for anything."
    },
    {
      title: "Your Birthday",
      date: "05/04/2026",
      icon: "🎂",
      note: "Celebrating the day the universe gave me my favorite person. Every day with you feels like a gift, but today is all about celebrating you."
    },
    {
      title: "Our First Fight",
      date: "20/03/2026",
      icon: "🥺",
      note: "Even when we're mad, I still love you. We fought, we cried, but most importantly, we learned. It just proved that our love is stronger than any disagreement."
    }
  ];

  // ===== Love Letters (unique per date in chronological order) =====
  const loveLetters = [
"Thinking about you still gives me the warmest feeling ever. Sometimes I randomly remember your smile, and suddenly my whole mood changes for the better. You have no idea how much peace you bring into my life.",

"The day you smiled at me like that became one of my favourite memories forever. It was such a small moment, but somehow it stayed with me. I think my heart secretly decided that day that you were special.",

"You understand me without me needing to explain myself. That kind of connection is rare, and honestly, it feels magical sometimes. Being understood by you feels like comfort.",

"Even today, your words can completely change my day. No matter how stressed or tired I am, one message from you somehow makes everything feel lighter.",

"I think about you every single day. Sometimes it’s random little things that remind me of you, and other times it’s just because my mind naturally goes to you first.",

"You care for me in ways you probably don’t even notice. The little questions, the tiny efforts, the way you remember small things — all of it means more to me than I can explain.",

"Your small messages have the power to fix my entire mood instantly. It’s crazy how just seeing your name on my screen can make me smile without even trying.",

"Your presence alone gives me peace. You don’t have to do anything special honestly — just knowing you are there makes life feel calmer somehow.",

"Every night I wonder if you thought about me too, even for a second. The thought of existing somewhere in your mind makes me happier than it probably should.",

"When you smile, I automatically smile too. And when you’re upset, I genuinely feel it in my heart. That’s when I realized how deeply I care about you.",

"Caring about you has quietly become part of my everyday routine now. Asking about your day, waiting for your messages, hoping you’re okay — it all feels natural to me.",

"Days feel strangely longer when you are busy. Even one small text from you is enough to make the entire day feel complete again.",

"Your laugh is honestly one of my favourite sounds in this world. It feels genuine, comforting, and somehow addictive in the best way possible.",

"Talking to you feels safe. I never feel judged around you, and that comfort is something I value more than you know.",

"Every conversation with you leaves behind a warm feeling that stays for hours. It’s like my heart doesn’t want the moment to end.",

"You are my favourite person to talk to. No matter what the topic is, conversations with you never feel boring to me.",

"Your smile can genuinely make everything better. There are days where that one smile from you becomes the best part of everything.",

"There’s a strange kind of peace attached to your name. Sometimes just hearing it or seeing it makes me feel calm instantly.",

"You have an invisible role in so much of my happiness. Your encouragement, your support, even your existence pushes me forward.",

"You somehow make the world feel softer and kinder. Life feels less heavy when you are around.",

"Every day I discover something new to admire about you. The more I know you, the more beautiful you become to me.",

"You are effortlessly kind, and that’s one of the most beautiful things about you. You care naturally, without expecting anything back.",

"I want to be there for you on every kind of day. The happy days, the stressful days, the boring days — all of them.",

"Your voice stays in my mind long after we stop talking. Sometimes I replay our conversations in my head just because they make me happy.",

"You never need to prove anything to anyone. The way you are already makes you incredibly special.",

"Sometimes I just sit there and feel lucky that I found you. Out of everyone in this world, somehow our paths crossed.",

"Your smile is priceless to me. No expensive thing in this world could ever compare to how beautiful it feels seeing you happy.",

"Every moment with you feels worth remembering. Even the simplest conversations become memories I hold close.",

"You deserve so much more love than you realize. I honestly wish you could see yourself through my eyes for once.",

"Thinking about you makes everything pause for a second. It’s like my mind forgets the world and focuses only on you.",

"You are not just comfort to me, you are strength too. Somehow you make me feel stronger without even trying.",

"Every notification from you still makes my heart skip a beat. I don’t think I’ll ever get used to that feeling.",

"Your trust means everything to me. I never want to be careless with something so precious.",

"Your goodnight texts are genuinely my favourite part of the day. Ending the day with you just feels right.",

"Your eyes say so much without words. Sometimes I feel like I can understand your emotions just by looking at you.",

"Whenever you doubt yourself, I wish you could borrow my eyes for a minute. Then you’d finally understand how amazing you really are.",

"Your happiness genuinely matters to me. Seeing you smile peacefully feels like a personal victory sometimes.",

"You make ordinary moments feel special. Even boring conversations somehow become meaningful with you.",

"You are the calmest part of my chaotic mind. Whenever life feels overwhelming, thoughts of you bring me back to peace.",

"I could honestly listen to you talk for hours. Even your random stories feel interesting to me because they come from you.",

"You feel like home to me in the most unexpected way. Safe, warm, comforting — everything at once.",

"I never get tired of talking to you. No matter how long we talk, it always feels too short somehow.",

"Your energy changes my entire mood instantly. It’s scary how much effect you have on my heart.",

"You make love feel easy and natural. Nothing forced, nothing complicated — just real feelings.",

"I love the way you care about people around you. It says so much about the kind of person you are inside.",

"You are beautiful in ways words honestly fail to explain. It’s not just your face, it’s your heart, your energy, your soul.",

"Even silence feels comfortable with you. That’s when I realized this connection is something truly special.",

"You are slowly becoming my favourite habit. Talking to you, thinking about you, missing you — all of it feels natural now.",

"I notice every little thing about you. The way you talk, the way you react, even the smallest details stay in my mind.",

"Your existence alone makes my life better. That’s probably the simplest and most honest truth I can tell you.",

"I love hearing about your day, even the smallest details. Somehow everything feels important when it’s about you.",

"You are the best unexpected thing that happened to me. I didn’t plan for you, but now I can’t imagine life without you.",

"You make me want to become a better person. Not because you ask me to, but because loving you inspires me naturally.",

"I never really understood peace until I met you. Now somehow your presence feels like the safest place in the world.",

"You are always somewhere on my mind. No matter how busy life gets, thoughts of you always find their way back.",

"The world genuinely feels lighter when you are around. Like problems become smaller and happiness becomes easier.",

"I wish you could see yourself the way I see you. Maybe then you’d finally understand how precious you really are.",

"Your care feels real, pure, and comforting. It’s one of the reasons I feel so attached to you.",

"You make my worst days easier just by existing. Sometimes your presence alone feels like emotional healing.",

"I want to keep making you smile for a very long time. Honestly, that has become one of my favourite goals.",

"You are more than special to me. At this point, you are deeply connected to my happiness itself.",

"I love you from bottom of my heat and I will always take care of you ",

"Tu majhi jaan aahes ",

"Tujha ek chota message suddha maza porna divas better banvto",


"You are not just my love, you are my peace. And I think that’s the most beautiful feeling anyone can ever give someone.",
"You have no idea how much I cherish every moment we share, especially the quiet ones.",
"Every text from you is like a little drop of joy in my day.",
"I never knew I could feel so deeply connected to someone until you came into my life.",
"You are the beautiful melody that plays constantly in my heart.",
"Your smile lights up my world even on the darkest of days.",
"I promise to always be by your side, supporting and loving you endlessly.",
"Each day with you feels like a beautiful dream I never want to wake up from."
];



  // ===== State =====
  let allMessages = []; // { date, time, sender, text, isSystem, isMedia, isContinuation }
  let dateMap = new Map(); // date string -> array of messages
  let uniqueTitlesMap = new Map();
  let activeDate = null;
  let searchTerm = '';

  // ===== Sender names (auto-detected) =====
  const SENDER_RAM = 'Ram Patil';
  const SENDER_JUI = 'Jui 🌸';

  // ===== Parse WhatsApp chat =====
  function parseChat(rawText) {
    const lines = rawText.split('\n');
    const messages = [];
    // WhatsApp format (Old/New): DD/MM/YY, HH:MM am/pm - Sender: Message OR [DD/MM/YY, HH:MM:SS PM] Sender: Message
    const msgRegex = /^\[?(\d{2}\/\d{2}\/\d{2}),\s(\d{1,2}:\d{2}(?::\d{2})?\s*(?:[ap]m|AM|PM|a\.m\.|p\.m\.))\]?\s(?:-\s)?(.+?):\s(.*)$/i;
    const systemRegex = /^\[?(\d{2}\/\d{2}\/\d{2}),\s(\d{1,2}:\d{2}(?::\d{2})?\s*(?:[ap]m|AM|PM|a\.m\.|p\.m\.))\]?\s(?:-\s)?(.+)$/i;

    for (let i = 0; i < lines.length; i++) {
      const line = lines[i].replace(/^[\u200E\u200F\u202A-\u202E]+/, '').trim();
      if (!line) continue;

      const msgMatch = line.match(msgRegex);
      if (msgMatch) {
        const [, date, time, sender, text] = msgMatch;

        // Skip the encryption notice
        if (text.includes('end-to-end encrypted')) continue;

        const isMedia = text.includes('(file attached)') || text.includes('<Media omitted>');

        messages.push({
          date,
          time,
          sender,
          text,
          isSystem: false,
          isMedia,
          isContinuation: false,
        });
      } else {
        const sysMatch = line.match(systemRegex);
        if (sysMatch) {
          // System message (no sender:)
          const [, date, time, text] = sysMatch;
          if (text.includes('end-to-end encrypted')) continue;
          messages.push({
            date,
            time,
            sender: null,
            text,
            isSystem: true,
            isMedia: false,
            isContinuation: false,
          });
        } else {
          // Continuation of previous message
          if (messages.length > 0) {
            messages[messages.length - 1].text += '\n' + line;
          }
        }
      }
    }

    return messages;
  }

  // ===== Render Calendar Home =====
  function renderSpecialDays() {
    specialDaysContainer.innerHTML = '';
    
    SPECIAL_DAYS.forEach((day) => {
      const card = document.createElement('div');
      card.className = 'special-day-card';
      card.innerHTML = `
        <div class="special-day-glow"></div>
        <div class="special-day-icon">${day.icon}</div>
        <div class="special-day-name">${day.title}</div>
        <div class="special-day-date">${day.date}</div>
      `;
      
      card.addEventListener('click', () => {
        specialNoteIcon.textContent = day.icon;
        specialNoteTitle.textContent = day.title;
        specialNoteDate.textContent = day.date;
        specialNoteBody.innerHTML = '';
        
        // Animated words
        const words = day.note.split(' ');
        words.forEach((word, i) => {
          const span = document.createElement('span');
          span.className = 'special-note-word';
          span.textContent = word;
          span.style.animationDelay = `${i * 0.05}s`;
          specialNoteBody.appendChild(span);
        });
        
        specialNoteBackdrop.classList.remove('hidden');
      });
      
      specialDaysContainer.appendChild(card);
    });
  }

  const calStripes = [
    'linear-gradient(90deg, #f43f5e, #fb7185)',
    'linear-gradient(90deg, #8b5cf6, #a78bfa)',
    'linear-gradient(90deg, #ec4899, #f472b6)',
    'linear-gradient(90deg, #06b6d4, #38bdf8)',
    'linear-gradient(90deg, #10b981, #34d399)',
    'linear-gradient(90deg, #f59e0b, #fbbf24)',
    'linear-gradient(90deg, #e11d48, #7c3aed)',
    'linear-gradient(90deg, #6366f1, #818cf8)',
  ];

  function renderCalendar() {
    renderSpecialDays();
    calBody.innerHTML = '';
    const sortedDates = sortDates([...dateMap.keys()]);
    const monthGroups = new Map();

    // Group by month
    for (const dateStr of sortedDates) {
      const key = getMonthYear(dateStr);
      if (!monthGroups.has(key)) monthGroups.set(key, []);
      monthGroups.get(key).push(dateStr);
    }

    let monthIdx = 0;
    let globalCardIdx = 0;

    for (const [monthYear, dates] of monthGroups) {
      const monthEl = document.createElement('div');
      monthEl.className = 'cal-month';
      monthEl.style.animationDelay = `${monthIdx * 0.1}s`;

      monthEl.innerHTML = `
        <div class="cal-month-header">
          <div class="cal-month-name">${monthYear}</div>
          <div class="cal-month-line"></div>
          <div class="cal-month-count">${dates.length} day${dates.length !== 1 ? 's' : ''}</div>
        </div>
        <div class="cal-grid"></div>
      `;

      const grid = monthEl.querySelector('.cal-grid');

      dates.forEach((dateStr) => {
        const msgs = dateMap.get(dateStr);
        const title = uniqueTitlesMap.get(dateStr) || '💕';
        const stripeGrad = calStripes[globalCardIdx % calStripes.length];
        const delayS = Math.min(globalCardIdx * 0.05, 2);

        const card = document.createElement('div');
        card.className = 'cal-day';
        card.style.animationDelay = `${delayS}s`;
        card.dataset.date = dateStr;

        card.innerHTML = `
          <div class="cal-day-glow"></div>
          <div class="cal-day-stripe" style="background: ${stripeGrad};"></div>
          <div class="cal-day-inner">
            <div class="cal-day-num">${getDayNum(dateStr)}</div>
            <div class="cal-day-name">${getDayName(dateStr)}</div>
            <div class="cal-day-title">${title}</div>
            <div class="cal-day-badge">${msgs.length} msgs</div>
          </div>
        `;

        // Click: ripple then open chat
        card.addEventListener('click', (e) => {
          // Ripple effect
          const ripple = document.createElement('div');
          ripple.className = 'cal-day-ripple';
          const rect = card.getBoundingClientRect();
          const size = Math.max(rect.width, rect.height);
          ripple.style.width = ripple.style.height = size + 'px';
          ripple.style.left = (e.clientX - rect.left - size / 2) + 'px';
          ripple.style.top = (e.clientY - rect.top - size / 2) + 'px';
          card.appendChild(ripple);
          setTimeout(() => ripple.remove(), 600);

          // Brief pause for the ripple, then open chat
          setTimeout(() => {
            calHome.classList.add('hidden');
            app.classList.remove('hidden');
            selectDate(dateStr);
          }, 280);
        });

        grid.appendChild(card);
        globalCardIdx++;
      });

      calBody.appendChild(monthEl);
      monthIdx++;
    }
  }

  // ===== Build date map =====
  function buildDateMap(messages) {
    const map = new Map();
    for (const msg of messages) {
      if (!map.has(msg.date)) {
        map.set(msg.date, []);
      }
      map.get(msg.date).push(msg);
    }
    return map;
  }

  // ===== Format date for display =====
  function formatDateDisplay(dateStr) {
    // dateStr = "DD/MM/YY"
    const [dd, mm, yy] = dateStr.split('/');
    const date = new Date(2000 + parseInt(yy), parseInt(mm) - 1, parseInt(dd));
    const options = { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' };
    return date.toLocaleDateString('en-IN', options);
  }

  // ===== Generate unique titles for each date =====
  function generateUniqueTitles() {
    const uniqueWords = [
      "Memories ✨", "Magic 🌟", "Us 💕", "Moments 🌸", "Butterflies 🦋", 
      "Heartbeats 💓", "Sweetness 🍬", "Smiles 😊", "Joy 🌼", "Love 💌", 
      "Together 💖", "Forever ♾️", "Giggles 😄", "Warmth 🌅", "Sparks ✨",
      "Euphoria 💫", "Bliss 🥰", "Connection 💞", "Trust 🤝", "Soulmates 👩‍❤️‍👨",
      "Destiny 🌌", "Harmony 🎶", "Peace 🕊️", "Laughter 😂", "Comfort 🧸",
      "Adore 😍", "Cherish 🎁", "Passion 🔥", "Affection 🫂", "Cuddles ☁️",
      "Moonlight 🌙", "Sunshine ☀️", "Starlight 🌠", "Daydreams 💭", "Whispers 🤫",
      "Promises 🤞", "Adventures 🗺️", "Journeys 🛤️", "Milestones 🏆", "Treasures 💎",
      "Special 🌟", "Precious 💖", "Beloved 💘", "Darling 💝", "Sweetheart 💗",
      "Beautiful 🌹", "Gorgeous 🌺", "Stunning 🌷", "Perfect 👌", "Flawless ✨",
      "Angelic 😇", "Heavenly ⛅", "Divine 🌈", "Magical 🪄", "Enchanting 🔮",
      "Captivating 👁️", "Mesmerizing 🌀", "Unforgettable 🧠", "Priceless 👑", "Unique ❄️",
      "One&Only 🥇", "Everything 🌍", "Universe 🌌", "Always ⏳", "Infinity ∞",
      "Eternity 🕰️", "Romance 💌", "Tender 💕", "Devotion 🛐", "Endless 🔄",
      "Glimmer ✨", "Radiance ☀️", "Serenity 😌", "Symphony 🎵", "Wholesome 🥰"
    ];
    
    const sortedDates = sortDates([...dateMap.keys()]);
    const usedTitles = new Set();
    let wordIndex = 0;
    
    for (const dateStr of sortedDates) {
      const msgs = dateMap.get(dateStr);
      const text = msgs.map(m => m.text.toLowerCase()).join(' ');
      
      let title = null;
      
      if (text.includes('happy birthday') || text.includes('bday')) title = "Birthday 🎉";
      else if (text.includes('modak')) title = "Modak 💕";
      else if (text.includes('sorry')) title = "Making Up 🥺";
      else if (text.includes('party')) title = "Party Vibes 🥳";
      else if (text.includes('dance')) title = "Dancing 💃";
      else if (text.includes('movie')) title = "Movie Time 🍿";
      
      if (title && !usedTitles.has(title)) {
        uniqueTitlesMap.set(dateStr, title);
        usedTitles.add(title);
        continue;
      }
      
      // If no keyword or already used, pick unique word
      while(usedTitles.has(uniqueWords[wordIndex])) {
        wordIndex = (wordIndex + 1) % uniqueWords.length;
      }
      
      title = uniqueWords[wordIndex];
      uniqueTitlesMap.set(dateStr, title);
      usedTitles.add(title);
      wordIndex = (wordIndex + 1) % uniqueWords.length;
    }
  }

  function getMonthYear(dateStr) {
    const [, mm, yy] = dateStr.split('/');
    const date = new Date(2000 + parseInt(yy), parseInt(mm) - 1, 1);
    return date.toLocaleDateString('en-IN', { month: 'long', year: 'numeric' });
  }

  function getDayNum(dateStr) {
    return dateStr.split('/')[0];
  }

  function getDayName(dateStr) {
    const [dd, mm, yy] = dateStr.split('/');
    const date = new Date(2000 + parseInt(yy), parseInt(mm) - 1, parseInt(dd));
    return date.toLocaleDateString('en-IN', { weekday: 'short' });
  }

  // ===== Sort dates chronologically =====
  function sortDates(dates) {
    return dates.sort((a, b) => {
      const [da, ma, ya] = a.split('/').map(Number);
      const [db, mb, yb] = b.split('/').map(Number);
      const dateA = new Date(2000 + ya, ma - 1, da);
      const dateB = new Date(2000 + yb, mb - 1, db);
      return dateA - dateB;
    });
  }

  // ===== Render sidebar =====
  function renderSidebar(filter = '') {
    dateList.innerHTML = '';
    const sortedDates = sortDates([...dateMap.keys()]);
    let currentMonth = '';
    let visibleCount = 0;

    for (const dateStr of sortedDates) {
      const msgs = dateMap.get(dateStr);

      // Filter
      if (filter) {
        const hasMatch = msgs.some((m) =>
          m.text.toLowerCase().includes(filter.toLowerCase())
        );
        if (!hasMatch) continue;
      }

      const monthYear = getMonthYear(dateStr);

      if (monthYear !== currentMonth) {
        currentMonth = monthYear;
        const monthLabel = document.createElement('div');
        monthLabel.className = 'date-month-group';
        monthLabel.innerHTML = `<div class="date-month-label">${monthYear}</div>`;
        dateList.appendChild(monthLabel);
      }

      const lastGroup = dateList.lastElementChild;
      const item = document.createElement('div');
      item.className = `date-item${activeDate === dateStr ? ' active' : ''}`;
      item.dataset.date = dateStr;
      item.style.animationDelay = `${Math.min(visibleCount * 0.06, 1.5)}s`;

      // Preview text
      const lastMsg = msgs[msgs.length - 1];
      let preview = lastMsg.text;
      if (lastMsg.isMedia) preview = '📎 Media';
      if (preview.length > 35) preview = preview.substring(0, 35) + '...';

      item.innerHTML = `
        <div class="date-item-day">
          <span class="date-item-day-num">${getDayNum(dateStr)}</span>
          <span class="date-item-day-name">${getDayName(dateStr)}</span>
        </div>
        <div class="date-item-info">
          <div class="date-item-date">${uniqueTitlesMap.get(dateStr)}</div>
          <div class="date-item-preview">${escapeHtml(preview)}</div>
        </div>
        <span class="date-item-badge">${msgs.length}</span>
      `;

      item.addEventListener('click', () => selectDate(dateStr));
      lastGroup.appendChild(item);
      visibleCount++;
    }

    dateCount.textContent = `${visibleCount} conversations`;
  }

  // ===== Render stats =====
  function renderStats() {
    const totalMsgs = allMessages.length;
    const ramMsgs = allMessages.filter((m) => m.sender === SENDER_RAM).length;
    const juiMsgs = allMessages.filter((m) => m.sender === SENDER_JUI).length;
    const totalDays = dateMap.size;

    sidebarStats.innerHTML = `
      <div class="stat-chip">
        <div class="stat-chip-value">${totalMsgs.toLocaleString()}</div>
        <div class="stat-chip-label">Messages</div>
      </div>
      <div class="stat-chip">
        <div class="stat-chip-value">${totalDays}</div>
        <div class="stat-chip-label">Days</div>
      </div>
    `;
  }

  // ===== Select a date =====
  function selectDate(dateStr) {
    activeDate = dateStr;

    // Update sidebar active
    $$('.date-item').forEach((el) => {
      el.classList.toggle('active', el.dataset.date === dateStr);
    });

    // Update topbar
    chatTitle.textContent = `Jui 🌸`;
    chatSubtitle.textContent = uniqueTitlesMap.get(dateStr);

    // Show love letter button
    letterBtn.classList.remove('hidden');

    // Render messages
    renderMessages(dateStr);

    // Show messages area
    emptyState.classList.add('hidden');
    messagesContainer.classList.remove('hidden');

    // Close sidebar on mobile
    closeSidebar();
  }

  // ===== Render messages =====
  function renderMessages(dateStr) {
    const msgs = dateMap.get(dateStr);
    if (!msgs) return;

    messagesEl.innerHTML = '';

    // Date pill
    const pill = document.createElement('div');
    pill.className = 'date-pill';
    pill.innerHTML = `<span>${uniqueTitlesMap.get(dateStr)}</span>`;
    messagesEl.appendChild(pill);

    let lastSender = null;

    msgs.forEach((msg, i) => {
      const div = document.createElement('div');
      div.style.animationDelay = `${Math.min(i * 0.02, 1)}s`;

      if (msg.isSystem) {
        div.className = 'message system';
        div.innerHTML = `
          <div class="message-bubble">
            <div class="message-text">${escapeHtml(msg.text)}</div>
          </div>
        `;
      } else {
        const isSent = msg.sender === SENDER_RAM;
        div.className = `message ${isSent ? 'sent' : 'received'}`;
        const showSender = msg.sender !== lastSender;

        let textContent = '';
        if (msg.isMedia) {
          const fileName = msg.text.replace(' (file attached)', '');
          textContent = `
            <div class="message-media">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <rect x="3" y="3" width="18" height="18" rx="2" ry="2"/>
                <circle cx="8.5" cy="8.5" r="1.5"/>
                <polyline points="21,15 16,10 5,21"/>
              </svg>
              <span>${escapeHtml(fileName)}</span>
            </div>
          `;
        } else {
          let text = escapeHtml(msg.text);
          // Highlight search
          if (searchTerm) {
            const regex = new RegExp(`(${escapeRegex(searchTerm)})`, 'gi');
            text = text.replace(regex, '<span class="highlight">$1</span>');
          }
          text = text.replace(/\n/g, '<br>');
          textContent = `<div class="message-text">${text}</div>`;
        }

        div.innerHTML = `
          <div class="message-bubble">
            ${showSender ? `<div class="message-sender">${escapeHtml(msg.sender === SENDER_RAM ? 'Modak' : msg.sender)}</div>` : ''}
            ${textContent}
            <div class="message-time">${msg.time}</div>
          </div>
        `;
      }

      messagesEl.appendChild(div);
      lastSender = msg.sender;
    });

    // Scroll to top
    messagesContainer.scrollTop = 0;
  }

  // ===== Sidebar toggle (mobile) =====
  function openSidebar() {
    sidebar.classList.add('open');
    getOrCreateOverlay().classList.add('active');
  }

  function closeSidebar() {
    sidebar.classList.remove('open');
    const overlay = document.querySelector('.sidebar-overlay');
    if (overlay) overlay.classList.remove('active');
  }

  function getOrCreateOverlay() {
    let overlay = document.querySelector('.sidebar-overlay');
    if (!overlay) {
      overlay = document.createElement('div');
      overlay.className = 'sidebar-overlay';
      overlay.addEventListener('click', closeSidebar);
      app.appendChild(overlay);
    }
    return overlay;
  }

  // ===== Floating hearts =====
  function createFloatingHearts() {
    const hearts = ['💕', '💖', '💗', '💝', '✨', '🌸', '💘', '❤️'];
    for (let i = 0; i < 15; i++) {
      const heart = document.createElement('span');
      heart.className = 'floating-heart';
      heart.textContent = hearts[Math.floor(Math.random() * hearts.length)];
      heart.style.left = Math.random() * 100 + '%';
      heart.style.animationDelay = Math.random() * 8 + 's';
      heart.style.animationDuration = 6 + Math.random() * 6 + 's';
      heart.style.fontSize = 0.8 + Math.random() * 1.2 + 'rem';
      heartsBg.appendChild(heart);
    }
  }

  // ===== Utility =====
  function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
  }

  function escapeRegex(string) {
    return string.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  }

  // ===== Load chat file =====
  async function loadChat() {
    try {
      const response = await fetch('chat.txt');
      const text = await response.text();
      allMessages = parseChat(text);
      dateMap = buildDateMap(allMessages);
      
      generateUniqueTitles();

      renderSidebar();
      renderStats();

      // Hide loading
      loadingOverlay.classList.add('hidden');
    } catch (err) {
      console.error('Failed to load chat:', err);
      loadingOverlay.innerHTML = `
        <div class="loading-spinner">
          <div class="spinner-heart">😢</div>
          <p>Couldn't load the chat. Make sure chat.txt is in the same folder.</p>
        </div>
      `;
    }
  }

  // ===== Event listeners =====

  // Disable enter button until password unlocked
  enterBtn.disabled = true;
  enterBtn.style.opacity = '0.4';
  enterBtn.style.pointerEvents = 'none';

  // Password gate
  function attemptUnlock() {
    const val = pwInput.value.trim().toLowerCase();
    if (val === CORRECT_PASSWORD) {
      isUnlocked = true;
      pwGate.classList.add('unlocked');
      enterBtn.disabled = false;
      enterBtn.style.opacity = '1';
      enterBtn.style.pointerEvents = 'auto';
    } else {
      pwError.classList.remove('hidden');
      // Re-trigger shake animation
      pwError.style.animation = 'none';
      void pwError.offsetWidth;
      pwError.style.animation = '';
      pwInput.value = '';
      pwInput.focus();
    }
  }

  pwSubmit.addEventListener('click', attemptUnlock);
  pwInput.addEventListener('keydown', (e) => {
    if (e.key === 'Enter') {
      attemptUnlock();
      return;
    }
    // Hide error on new typing
    if (!pwError.classList.contains('hidden')) {
      pwError.classList.add('hidden');
    }
  });

  // Focus the password input on load
  setTimeout(() => pwInput.focus(), 500);

  enterBtn.addEventListener('click', () => {
    if (!isUnlocked) return;
    landing.classList.add('hidden');
    // Show calendar home instead of going straight to chat
    calHome.classList.remove('hidden');
    renderCalendar();
  });

  // Open chat view button on calendar
  openChatBtn.addEventListener('click', () => {
    calHome.classList.add('hidden');
    app.classList.remove('hidden');
  });

  // Love letter button — word-by-word animated reveal
  letterBtn.addEventListener('click', () => {
    if (!activeDate) return;
    const sortedDates = sortDates([...dateMap.keys()]);
    const idx = sortedDates.indexOf(activeDate);
    const msg = loveLetters[Math.min(idx, loveLetters.length - 1)];

    // Clear previous content
    letterBody.innerHTML = '';

    // Re-trigger sign animation
    letterSign.style.animation = 'none';
    void letterSign.offsetWidth;
    letterSign.style.animation = '';

    // Animate words one by one
    const words = msg.split(' ');
    words.forEach((word, i) => {
      const span = document.createElement('span');
      span.className = 'letter-word';
      span.textContent = word;
      span.style.animationDelay = `${i * 0.07}s`;
      letterBody.appendChild(span);
    });

    letterBackdrop.classList.remove('hidden');
  });

  letterClose.addEventListener('click', () => letterBackdrop.classList.add('hidden'));
  letterBackdrop.addEventListener('click', (e) => {
    if (e.target === letterBackdrop) letterBackdrop.classList.add('hidden');
  });

  specialNoteClose.addEventListener('click', () => specialNoteBackdrop.classList.add('hidden'));
  specialNoteBackdrop.addEventListener('click', (e) => {
    if (e.target === specialNoteBackdrop) specialNoteBackdrop.classList.add('hidden');
  });

  navCalBtn.addEventListener('click', () => {
    navCalBtn.classList.add('active');
    navSpecialBtn.classList.remove('active');
    calBody.classList.remove('hidden');
    specialDaysWrap.classList.add('hidden');
  });

  navSpecialBtn.addEventListener('click', () => {
    navSpecialBtn.classList.add('active');
    navCalBtn.classList.remove('active');
    specialDaysWrap.classList.remove('hidden');
    calBody.classList.add('hidden');
  });

  menuBtn.addEventListener('click', openSidebar);
  sidebarClose.addEventListener('click', closeSidebar);

  backToCalBtn.addEventListener('click', () => {
    app.classList.add('hidden');
    calHome.classList.remove('hidden');
  });

  // Search
  let searchTimeout;
  searchInput.addEventListener('input', (e) => {
    clearTimeout(searchTimeout);
    searchTimeout = setTimeout(() => {
      searchTerm = e.target.value.trim();
      renderSidebar(searchTerm);
      // If a date is active, re-render messages with highlights
      if (activeDate && dateMap.has(activeDate)) {
        renderMessages(activeDate);
      }
    }, 250);
  });

  // Keyboard shortcut: Escape to close sidebar
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
      closeSidebar();
    }
  });

  // ===== Init =====
  createFloatingHearts();
  loadChat();

  // ===== Live Together Counter =====
  const startDate = new Date('2026-01-26T00:00:00+05:30');
  const cDays  = $('#cDays');
  const cHours = $('#cHours');
  const cMins  = $('#cMins');
  const cSecs  = $('#cSecs');

  function pad(n, len = 2) {
    return String(n).padStart(len, '0');
  }

  function tickCounter() {
    const now = new Date();
    const diff = Math.max(0, now - startDate);
    const totalSecs = Math.floor(diff / 1000);
    const s = totalSecs % 60;
    const m = Math.floor(totalSecs / 60) % 60;
    const h = Math.floor(totalSecs / 3600) % 24;
    const d = Math.floor(totalSecs / 86400);

    cDays.textContent  = pad(d, 3);
    cHours.textContent = pad(h);
    cMins.textContent  = pad(m);

    // Animate seconds tick
    cSecs.classList.remove('tick');
    void cSecs.offsetWidth; // reflow
    cSecs.textContent = pad(s);
    cSecs.classList.add('tick');
    setTimeout(() => cSecs.classList.remove('tick'), 200);
  }

  tickCounter();
  setInterval(tickCounter, 1000);

  // Click to burst hearts effect
  document.addEventListener('click', (e) => {
    if (e.target.closest('.sidebar') || e.target.closest('.chat-topbar') || e.target.closest('.letter-modal')) return;
    for (let i = 0; i < 3; i++) {
      const heart = document.createElement('div');
      heart.className = 'click-heart';
      heart.textContent = ['💕', '💖', '✨', '🌸', '❤️'][Math.floor(Math.random() * 5)];
      heart.style.left = e.clientX + 'px';
      heart.style.top = e.clientY + 'px';
      const xOffset = (Math.random() - 0.5) * 80;
      const yOffset = (Math.random() - 1) * 100;
      heart.style.setProperty('--tx', `${xOffset}px`);
      heart.style.setProperty('--ty', `${yOffset}px`);
      document.body.appendChild(heart);
      setTimeout(() => heart.remove(), 1000);
    }
  });

  // ===== Cursor sparkle trail =====
  const trailEmojis = ['✨', '💖', '💕', '🌸', '⭐', '💗', '❤️'];
  let lastTrailTime = 0;

  document.addEventListener('mousemove', (e) => {
    const now = Date.now();
    // Throttle: one sparkle every 60ms
    if (now - lastTrailTime < 60) return;
    lastTrailTime = now;

    const spark = document.createElement('span');
    spark.className = 'cursor-sparkle';
    spark.textContent = trailEmojis[Math.floor(Math.random() * trailEmojis.length)];

    // Random offset so they don't all stack on the exact cursor point
    const ox = (Math.random() - 0.5) * 20;
    const oy = (Math.random() - 0.5) * 20;
    spark.style.left = (e.clientX + ox) + 'px';
    spark.style.top  = (e.clientY + oy) + 'px';

    // Random drift direction
    const driftX = (Math.random() - 0.5) * 40;
    const driftY = -(20 + Math.random() * 30);
    spark.style.setProperty('--dx', `${driftX}px`);
    spark.style.setProperty('--dy', `${driftY}px`);
    spark.style.fontSize = (0.5 + Math.random() * 0.7) + 'rem';

    document.body.appendChild(spark);
    setTimeout(() => spark.remove(), 800);
  });
})();
