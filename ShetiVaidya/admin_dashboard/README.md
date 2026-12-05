# शेतीवैद्य (ShetiVaidya) • Admin Dashboard

A modern, responsive, web-based Admin Dashboard for **ShetiVaidya (शेतीवैद्य)** to onboard, verify, and manage agricultural experts (कृषी तज्ज्ञ) who provide video call and chat consultations to farmers.

Designed with ShetiVaidya's signature faint green & crisp white aesthetic, soft rounded styling, and bilingual Marathi/English support.

---

## 🚀 Quick Start (३ सोपे पर्याय)

### Option 1: Node.js Server (Recommended - With Persistent REST API)
No external npm packages required! Uses native Node.js:
```bash
cd admin_dashboard
npm start
# OR
node server.js
```
Open **[http://localhost:3000](http://localhost:3000)** in your browser.
Any added or edited experts are automatically persisted to `data/experts.json`.

---

### Option 2: Direct Browser Open (Offline / Zero Setup)
Double-click `index.html` or run:
```bash
open admin_dashboard/index.html
```
The dashboard will seamlessly use browser `localStorage` and seed data.

---

### Option 3: Python Simple Server
```bash
cd admin_dashboard
python3 -m http.server 3000
```
Then visit **[http://localhost:3000](http://localhost:3000)**.

---

## ✨ Features (वैशिष्ट्ये)

1. **Add New Expert Modal Form (`नवीन कृषी तज्ज्ञ जोडा`)**:
   - Marathi Full Name (`तज्ज्ञांचे नाव: उदा. तज्ज्ञ गणेश गायकवाड`)
   - English Name (`Full Name: e.g. Dr. Ganesh Gaikwad`)
   - Qualification & Degree (`शिक्षण व पात्रता: उदा. एम.एस्सी. कृषी कीटकशास्त्र`)
   - Specialty Focus Area (`तज्ज्ञता क्षेत्र: उदा. कापूस बोंडअळी व कीड नियंत्रण`)
   - Experience in Years (`अनुभव वर्षे`)
   - Interactive Supported Crops Multi-Selector (`कापूस`, `सोयाबीन`, `ऊस`, `कांदा`, `गहू`, `तूर/हरभरा`, `द्राक्षे/डाळिंब`, `भाजीपाला`)
   - Initial Farmer Rating & Location
   - Mobile Number & Email
   - Availability Status (`उपलब्ध (Active)`, `व्यस्त (Busy)`, `सुट्टीवर (On Leave)`)
   - Live Preview Card: Updates in real time as the admin types, showing how the expert appears in the farmer's mobile app.

2. **Directory & Real-time Filtering**:
   - Instant live search across names, qualifications, specialties, and contact details.
   - One-click crop filter chips with counts.
   - Status filter dropdown (`Active`, `Busy`, `On Leave`).
   - Switch between **Card Grid View** and **Tabular Data View**.

3. **Crop Coverage Matrix (`पिकनिहाय तज्ज्ञ उपलब्धता`)**:
   - Visual audit showing how many experts cover each crop, ensuring farmers always have an available expert for their crop.

4. **Data Management & Export**:
   - **Export JSON**: Download the updated expert list in clean JSON format matching `ShetiVaidyaRepository`.
   - **Reset to Seed**: Restore default certified experts anytime.
   - Inline status toggle and safe deletion with confirmation.

---

## 🔌 REST API Endpoints

When running `node server.js`:

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/experts` | Get all registered agricultural experts |
| `POST` | `/api/experts` | Add a new expert (auto-generates ID & initials) |
| `PUT` | `/api/experts/:id` | Update an existing expert's credentials or crops |
| `DELETE` | `/api/experts/:id` | Delete an expert |
| `GET` | `/api/crops` | Get supported crops list |
| `GET` | `/api/stats` | Get KPI metrics (total, active, coverage, ratings) |
| `POST` | `/api/reset` | Reset expert dataset to seed data |

---

## 📁 File Structure

```
admin_dashboard/
├── index.html           # Single Page Web Application UI
├── css/
│   └── style.css        # Responsive styling (faint green & white theme)
├── js/
│   ├── data.js          # Default seed dataset for crops & experts
│   ├── storage.js       # LocalStorage + REST API synchronization layer
│   └── app.js           # Client-side reactivity, validation, and search
├── data/
│   ├── experts.json     # JSON store for experts (read/written by server.js)
│   └── crops.json       # JSON store for crops
├── server.js            # Zero-dependency Node.js HTTP/REST server
├── package.json         # Package metadata and start scripts
└── README.md            # Documentation and instructions
```

