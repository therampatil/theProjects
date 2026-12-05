/**
 * ShetiVaidya (शेतीवैद्य) Admin Dashboard
 * Core Application Logic & Interactive State
 */

(function () {
  'use strict';

  // State
  let allExperts = [];
  let allCrops = [];
  let selectedCropFilter = 'all';
  let selectedStatusFilter = 'all';
  let searchQuery = '';
  let viewMode = 'grid'; // 'grid' | 'table'
  let activeEditingId = null;
  let activeDeletingId = null;

  // DOM Elements
  const els = {
    // Stats
    totalExpertsEl: document.getElementById('statTotalExperts'),
    activeExpertsEl: document.getElementById('statActiveExperts'),
    coveragePercentEl: document.getElementById('statCoveragePercent'),
    avgRatingEl: document.getElementById('statAvgRating'),
    totalConsultationsEl: document.getElementById('statTotalConsultations'),

    // Containers
    cropFiltersRow: document.getElementById('cropFiltersRow'),
    expertsGrid: document.getElementById('expertsGrid'),
    expertsTableBody: document.getElementById('expertsTableBody'),
    expertsTableView: document.getElementById('expertsTableView'),
    emptyState: document.getElementById('emptyState'),
    cropCoverageGrid: document.getElementById('cropCoverageGrid'),
    connectionStatusPill: document.getElementById('connectionStatusPill'),

    // Controls
    searchInput: document.getElementById('searchInput'),
    statusFilterSelect: document.getElementById('statusFilterSelect'),
    btnGridView: document.getElementById('btnGridView'),
    btnTableView: document.getElementById('btnTableView'),
    btnAddExpert: document.getElementById('btnAddExpert'),
    btnResetData: document.getElementById('btnResetData'),
    btnExportJson: document.getElementById('btnExportJson'),

    // Expert Modal
    expertModal: document.getElementById('expertModal'),
    modalTitle: document.getElementById('modalTitle'),
    expertForm: document.getElementById('expertForm'),
    btnCancelModal: document.getElementById('btnCancelModal'),
    btnCloseModal: document.getElementById('btnCloseModal'),
    btnSaveExpert: document.getElementById('btnSaveExpert'),

    // Form Inputs
    inputNameMarathi: document.getElementById('inputNameMarathi'),
    inputNameEnglish: document.getElementById('inputNameEnglish'),
    inputQualification: document.getElementById('inputQualification'),
    inputSpecialty: document.getElementById('inputSpecialty'),
    inputExperience: document.getElementById('inputExperience'),
    inputInitials: document.getElementById('inputInitials'),
    inputPhone: document.getElementById('inputPhone'),
    inputEmail: document.getElementById('inputEmail'),
    inputLocation: document.getElementById('inputLocation'),
    inputStatus: document.getElementById('inputStatus'),
    inputRating: document.getElementById('inputRating'),
    inputBio: document.getElementById('inputBio'),
    cropsSelectorGrid: document.getElementById('cropsSelectorGrid'),

    // Form Live Preview
    previewAvatar: document.getElementById('previewAvatar'),
    previewNameMarathi: document.getElementById('previewNameMarathi'),
    previewNameEnglish: document.getElementById('previewNameEnglish'),
    previewQualification: document.getElementById('previewQualification'),
    previewSpecialty: document.getElementById('previewSpecialty'),
    previewCrops: document.getElementById('previewCrops'),
    previewStatus: document.getElementById('previewStatus'),

    // Delete Modal
    deleteModal: document.getElementById('deleteModal'),
    deleteTargetName: document.getElementById('deleteTargetName'),
    btnConfirmDelete: document.getElementById('btnConfirmDelete'),
    btnCancelDelete: document.getElementById('btnCancelDelete'),

    // Details Modal
    detailsModal: document.getElementById('detailsModal'),
    detailsModalBody: document.getElementById('detailsModalBody'),
    btnCloseDetails: document.getElementById('btnCloseDetails'),

    // Toast Container
    toastContainer: document.getElementById('toastContainer'),
  };

  // --- Initialization ---
  async function init() {
    setupEventListeners();
    await loadData();
    checkConnectionMode();
  }

  async function checkConnectionMode() {
    const isApi = await window.ShetiStorage.isUsingApi();
    if (els.connectionStatusPill) {
      if (isApi) {
        els.connectionStatusPill.innerHTML = `
          <span class="status-dot" style="background-color: #2e7d32"></span>
          <span>REST API Connected</span>
        `;
        els.connectionStatusPill.className = 'status-pill status-active';
      } else {
        els.connectionStatusPill.innerHTML = `
          <span class="status-dot" style="background-color: #f57f17"></span>
          <span>Offline / LocalStorage</span>
        `;
        els.connectionStatusPill.className = 'status-pill status-busy';
      }
    }
  }

  async function loadData() {
    try {
      allCrops = await window.ShetiStorage.getCrops();
      allExperts = await window.ShetiStorage.getExperts();
      renderCropFilterChips();
      renderCropsSelectorInForm();
      renderAll();
    } catch (err) {
      console.error('Failed to load data:', err);
      showToast('माहिती लोड करण्यात अडचण आली.', 'error');
    }
  }

  function renderAll() {
    renderStats();
    renderFilteredExperts();
    renderCropCoverageMatrix();
  }

  // --- Rendering Functions ---

  function renderStats() {
    const total = allExperts.length;
    const active = allExperts.filter((e) => e.status === 'active').length;
    const totalConsultations = allExperts.reduce(
      (sum, e) => sum + (e.consultationsCount || 0),
      0
    );
    const avgRating = total
      ? (
          allExperts.reduce((sum, e) => sum + (e.rating || 4.8), 0) / total
        ).toFixed(1)
      : '5.0';

    const coveredSet = new Set();
    allExperts.forEach((e) => {
      (e.supportedCropIds || []).forEach((c) => coveredSet.add(c));
    });
    const coveragePercent = allCrops.length
      ? Math.round((coveredSet.size / allCrops.length) * 100)
      : 100;

    if (els.totalExpertsEl) els.totalExpertsEl.textContent = total;
    if (els.activeExpertsEl) els.activeExpertsEl.textContent = active;
    if (els.coveragePercentEl) {
      els.coveragePercentEl.textContent = `${coveredSet.size}/${allCrops.length} (${coveragePercent}%)`;
    }
    if (els.avgRatingEl) els.avgRatingEl.textContent = `${avgRating} ★`;
    if (els.totalConsultationsEl) {
      els.totalConsultationsEl.textContent = `${totalConsultations.toLocaleString()}+`;
    }
  }

  function renderCropFilterChips() {
    if (!els.cropFiltersRow) return;

    let html = `
      <div class="filter-chip ${selectedCropFilter === 'all' ? 'active' : ''}" data-crop="all">
        <span>🌱</span>
        <span>सर्व पिके (${allExperts.length})</span>
      </div>
    `;

    allCrops.forEach((crop) => {
      const count = allExperts.filter((e) =>
        (e.supportedCropIds || []).includes(crop.id)
      ).length;
      const isSelected = selectedCropFilter === crop.id;
      html += `
        <div class="filter-chip ${isSelected ? 'active' : ''}" data-crop="${crop.id}">
          <span>${crop.icon}</span>
          <span>${crop.nameMarathi} (${count})</span>
        </div>
      `;
    });

    els.cropFiltersRow.innerHTML = html;

    els.cropFiltersRow.querySelectorAll('.filter-chip').forEach((chip) => {
      chip.addEventListener('click', () => {
        selectedCropFilter = chip.getAttribute('data-crop');
        renderCropFilterChips();
        renderFilteredExperts();
      });
    });
  }

  function getFilteredExperts() {
    return allExperts.filter((expert) => {
      // Crop match
      if (
        selectedCropFilter !== 'all' &&
        !(expert.supportedCropIds || []).includes(selectedCropFilter)
      ) {
        return false;
      }

      // Status match
      if (
        selectedStatusFilter !== 'all' &&
        expert.status !== selectedStatusFilter
      ) {
        return false;
      }

      // Search match
      if (searchQuery.trim()) {
        const q = searchQuery.toLowerCase().trim();
        const marathiName = (expert.nameMarathi || '').toLowerCase();
        const engName = (expert.nameEnglish || '').toLowerCase();
        const specialty = (expert.specialtyMarathi || '').toLowerCase();
        const qualification = (expert.qualificationMarathi || '').toLowerCase();
        const phone = (expert.phone || '').toLowerCase();
        const location = (expert.location || '').toLowerCase();

        const matches =
          marathiName.includes(q) ||
          engName.includes(q) ||
          specialty.includes(q) ||
          qualification.includes(q) ||
          phone.includes(q) ||
          location.includes(q);

        if (!matches) return false;
      }

      return true;
    });
  }

  function renderFilteredExperts() {
    const list = getFilteredExperts();

    if (list.length === 0) {
      if (els.expertsGrid) els.expertsGrid.style.display = 'none';
      if (els.expertsTableView) els.expertsTableView.style.display = 'none';
      if (els.emptyState) els.emptyState.style.display = 'block';
      return;
    }

    if (els.emptyState) els.emptyState.style.display = 'none';

    if (viewMode === 'grid') {
      if (els.expertsGrid) {
        els.expertsGrid.style.display = 'grid';
        els.expertsGrid.innerHTML = list.map((e) => buildExpertCardHtml(e)).join('');
      }
      if (els.expertsTableView) els.expertsTableView.style.display = 'none';
    } else {
      if (els.expertsGrid) els.expertsGrid.style.display = 'none';
      if (els.expertsTableView) {
        els.expertsTableView.style.display = 'block';
        if (els.expertsTableBody) {
          els.expertsTableBody.innerHTML = list
            .map((e) => buildExpertTableRowHtml(e))
            .join('');
        }
      }
    }

    attachCardActions();
  }

  function buildExpertCardHtml(expert) {
    const cropBadges = (expert.supportedCropIds || [])
      .map((cropId) => {
        const crop = allCrops.find((c) => c.id === cropId);
        return crop
          ? `<span class="crop-badge">${crop.icon} ${crop.nameMarathi}</span>`
          : '';
      })
      .join('');

    const statusLabel =
      expert.status === 'active'
        ? 'उपलब्ध (Active)'
        : expert.status === 'busy'
        ? 'व्यस्त (Busy)'
        : 'सुट्टीवर (On Leave)';

    return `
      <div class="expert-card" data-id="${expert.id}">
        <div class="expert-card-header">
          <div class="expert-avatar-wrap">
            <div class="expert-avatar">${escapeHtml(expert.initials || 'तज्ज्ञ')}</div>
            <div class="expert-name-block">
              <div class="expert-marathi-name">${escapeHtml(expert.nameMarathi)}</div>
              ${
                expert.nameEnglish
                  ? `<div class="expert-english-name">${escapeHtml(expert.nameEnglish)}</div>`
                  : ''
              }
            </div>
          </div>
          <span class="status-pill status-${expert.status || 'active'}">
            <span class="status-dot"></span>
            <span>${statusLabel}</span>
          </span>
        </div>

        <div class="expert-qualification">${escapeHtml(expert.qualificationMarathi)}</div>
        <div class="expert-specialty">${escapeHtml(expert.specialtyMarathi)}</div>

        <div class="expert-metrics-row">
          <span class="metric-badge metric-rating">★ ${Number(expert.rating || 5).toFixed(1)}</span>
          <span class="metric-badge">💼 ${expert.experienceYears || 1} वर्षे अनुभव</span>
          ${
            expert.location
              ? `<span class="metric-badge">📍 ${escapeHtml(expert.location)}</span>`
              : ''
          }
        </div>

        <div class="expert-crops-chips">
          ${cropBadges || '<span style="font-size:12px;color:var(--text-muted)">कोणतेही पीक जोडलेले नाही</span>'}
        </div>

        <div class="expert-card-footer">
          <div class="expert-contact-quick">
            ${expert.phone ? `📞 ${escapeHtml(expert.phone)}` : 'सल्ला दर: ₹15 / 5 मि.'}
          </div>
          <div class="expert-actions-row">
            <button class="btn-icon btn-view" title="तपशील पहा" data-id="${expert.id}">
              <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
            </button>
            <button class="btn-icon btn-edit" title="माहिती बदला" data-id="${expert.id}">
              <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"></path><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"></path></svg>
            </button>
            <button class="btn-icon btn-toggle-status" title="स्थिती बदला (उपलब्ध / व्यस्त)" data-id="${expert.id}">
              <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18.36 6.64a9 9 0 1 1-12.73 0"></path><line x1="12" y1="2" x2="12" y2="12"></line></svg>
            </button>
            <button class="btn-icon btn-danger-outline btn-delete" title="काढून टाका" data-id="${expert.id}">
              <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="3 6 5 6 21 6"></polyline><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path></svg>
            </button>
          </div>
        </div>
      </div>
    `;
  }

  function buildExpertTableRowHtml(expert) {
    const cropBadges = (expert.supportedCropIds || [])
      .map((cropId) => {
        const crop = allCrops.find((c) => c.id === cropId);
        return crop ? `<span class="crop-badge">${crop.icon} ${crop.nameMarathi}</span>` : '';
      })
      .join(' ');

    const statusLabel =
      expert.status === 'active'
        ? 'उपलब्ध'
        : expert.status === 'busy'
        ? 'व्यस्त'
        : 'सुट्टीवर';

    return `
      <tr data-id="${expert.id}">
        <td>
          <div class="table-expert-cell">
            <div class="table-avatar">${escapeHtml(expert.initials || 'तज्ज्ञ')}</div>
            <div>
              <div style="font-weight:700">${escapeHtml(expert.nameMarathi)}</div>
              <div style="font-size:11.5px;color:var(--text-muted)">${escapeHtml(expert.nameEnglish || '')}</div>
            </div>
          </div>
        </td>
        <td>
          <div style="font-weight:600;color:var(--primary)">${escapeHtml(expert.qualificationMarathi)}</div>
          <div style="font-size:12px;color:var(--text-secondary)">${escapeHtml(expert.specialtyMarathi)}</div>
        </td>
        <td>
          <span style="font-weight:600">${expert.experienceYears} वर्षे</span>
        </td>
        <td>
          <div style="display:flex;flex-wrap:wrap;gap:4px;max-width:260px">${cropBadges}</div>
        </td>
        <td>
          <span class="status-pill status-${expert.status || 'active'}">
            <span class="status-dot"></span>
            <span>${statusLabel}</span>
          </span>
        </td>
        <td>
          <span style="color:#d97706;font-weight:700">★ ${Number(expert.rating || 5).toFixed(1)}</span>
        </td>
        <td>
          <div class="expert-actions-row">
            <button class="btn-icon btn-view" title="पहा" data-id="${expert.id}">
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
            </button>
            <button class="btn-icon btn-edit" title="बदला" data-id="${expert.id}">
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"></path><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"></path></svg>
            </button>
            <button class="btn-icon btn-danger-outline btn-delete" title="हटवा" data-id="${expert.id}">
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"></polyline><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path></svg>
            </button>
          </div>
        </td>
      </tr>
    `;
  }

  function renderCropCoverageMatrix() {
    if (!els.cropCoverageGrid) return;

    let html = '';
    allCrops.forEach((crop) => {
      const assignedExperts = allExperts.filter((e) =>
        (e.supportedCropIds || []).includes(crop.id)
      );
      const count = assignedExperts.length;
      const isGood = count >= 2;

      html += `
        <div class="coverage-card">
          <div class="coverage-crop-info">
            <span class="coverage-icon">${crop.icon}</span>
            <div>
              <div class="coverage-name">${crop.nameMarathi}</div>
              <div style="font-size:11px;color:var(--text-muted)">${crop.nameEnglish}</div>
            </div>
          </div>
          <span class="coverage-count-pill ${isGood ? 'coverage-good' : 'coverage-low'}">
            ${count} तज्ज्ञ ${isGood ? '✓' : '• कमी'}
          </span>
        </div>
      `;
    });

    els.cropCoverageGrid.innerHTML = html;
  }

  function renderCropsSelectorInForm(selectedIds = []) {
    if (!els.cropsSelectorGrid) return;

    els.cropsSelectorGrid.innerHTML = allCrops
      .map((crop) => {
        const isChecked = selectedIds.includes(crop.id);
        return `
          <label class="crop-select-chip ${isChecked ? 'selected' : ''}" data-crop-id="${crop.id}">
            <input type="checkbox" value="${crop.id}" ${isChecked ? 'checked' : ''} />
            <span>${crop.icon}</span>
            <span>${crop.nameMarathi}</span>
          </label>
        `;
      })
      .join('');

    els.cropsSelectorGrid.querySelectorAll('input[type="checkbox"]').forEach((box) => {
      box.addEventListener('change', (e) => {
        const chip = e.target.closest('.crop-select-chip');
        if (e.target.checked) {
          chip.classList.add('selected');
        } else {
          chip.classList.remove('selected');
        }
        updateFormLivePreview();
      });
    });
  }

  // --- Modal & Live Preview ---

  function openAddModal() {
    activeEditingId = null;
    els.modalTitle.textContent = 'नवीन कृषी तज्ज्ञ जोडा (Add New Expert)';
    els.expertForm.reset();
    els.inputRating.value = '4.9';
    els.inputExperience.value = '5';
    els.inputStatus.value = 'active';

    renderCropsSelectorInForm(['cotton', 'soybean']);
    updateFormLivePreview();

    els.expertModal.classList.add('open');
    setTimeout(() => els.inputNameMarathi.focus(), 150);
  }

  function openEditModal(id) {
    const expert = allExperts.find((e) => e.id === id);
    if (!expert) return;

    activeEditingId = id;
    els.modalTitle.textContent = `तज्ज्ञ माहिती संपादन (${expert.nameMarathi})`;

    els.inputNameMarathi.value = expert.nameMarathi || '';
    els.inputNameEnglish.value = expert.nameEnglish || '';
    els.inputQualification.value = expert.qualificationMarathi || '';
    els.inputSpecialty.value = expert.specialtyMarathi || '';
    els.inputExperience.value = expert.experienceYears || 5;
    els.inputInitials.value = expert.initials || '';
    els.inputPhone.value = expert.phone || '';
    els.inputEmail.value = expert.email || '';
    els.inputLocation.value = expert.location || '';
    els.inputStatus.value = expert.status || 'active';
    els.inputRating.value = expert.rating || 4.9;
    els.inputBio.value = expert.bioMarathi || '';

    renderCropsSelectorInForm(expert.supportedCropIds || []);
    updateFormLivePreview();

    els.expertModal.classList.add('open');
  }

  function closeModal() {
    els.expertModal.classList.remove('open');
    activeEditingId = null;
  }

  function updateFormLivePreview() {
    const nameMarathi = els.inputNameMarathi.value.trim() || 'तज्ज्ञांचे नाव येथे दिसेल';
    const nameEng = els.inputNameEnglish.value.trim();
    const qual = els.inputQualification.value.trim() || 'शिक्षण / पदवी';
    const spec = els.inputSpecialty.value.trim() || 'तज्ज्ञता क्षेत्र';
    const customInitials = els.inputInitials.value.trim();
    const initials = customInitials || window.ShetiStorage.generateInitials(nameMarathi);

    els.previewAvatar.textContent = initials;
    els.previewNameMarathi.textContent = nameMarathi;
    els.previewNameEnglish.textContent = nameEng || 'Expert Name';
    els.previewQualification.textContent = qual;
    els.previewSpecialty.textContent = spec;

    const checkedCrops = getSelectedCropIdsFromForm();
    if (checkedCrops.length > 0) {
      els.previewCrops.innerHTML = checkedCrops
        .map((cid) => {
          const c = allCrops.find((item) => item.id === cid);
          return c ? `<span class="crop-badge">${c.icon} ${c.nameMarathi}</span>` : '';
        })
        .join(' ');
    } else {
      els.previewCrops.innerHTML =
        '<span style="font-size:12px;color:var(--text-muted)">किमान १ पीक निवडा</span>';
    }

    const st = els.inputStatus.value;
    els.previewStatus.className = `status-pill status-${st}`;
    els.previewStatus.innerHTML = `
      <span class="status-dot"></span>
      <span>${st === 'active' ? 'उपलब्ध' : st === 'busy' ? 'व्यस्त' : 'सुट्टीवर'}</span>
    `;
  }

  function getSelectedCropIdsFromForm() {
    const selected = [];
    if (!els.cropsSelectorGrid) return selected;
    els.cropsSelectorGrid.querySelectorAll('input[type="checkbox"]:checked').forEach((c) => {
      selected.push(c.value);
    });
    return selected;
  }

  // --- Save / Delete / Status Actions ---

  async function handleSaveExpert(e) {
    e.preventDefault();

    const nameMarathi = els.inputNameMarathi.value.trim();
    const qualificationMarathi = els.inputQualification.value.trim();
    const specialtyMarathi = els.inputSpecialty.value.trim();
    const experienceYears = Number(els.inputExperience.value) || 1;
    const supportedCropIds = getSelectedCropIdsFromForm();

    if (!nameMarathi) {
      showToast('कृपया तज्ज्ञांचे मराठी नाव टाका.', 'error');
      els.inputNameMarathi.focus();
      return;
    }
    if (!qualificationMarathi) {
      showToast('कृपया तज्ज्ञांचे शिक्षण/पात्रता टाका.', 'error');
      els.inputQualification.focus();
      return;
    }
    if (supportedCropIds.length === 0) {
      showToast('कृपया किमान एक पीक निवडा.', 'error');
      return;
    }

    const payload = {
      nameMarathi,
      nameEnglish: els.inputNameEnglish.value.trim(),
      qualificationMarathi,
      specialtyMarathi: specialtyMarathi || 'कृषी सल्लागार',
      experienceYears,
      initials:
        els.inputInitials.value.trim() ||
        window.ShetiStorage.generateInitials(nameMarathi),
      supportedCropIds,
      phone: els.inputPhone.value.trim(),
      email: els.inputEmail.value.trim(),
      location: els.inputLocation.value.trim(),
      status: els.inputStatus.value,
      rating: Number(els.inputRating.value) || 5.0,
      bioMarathi: els.inputBio.value.trim(),
    };

    try {
      if (activeEditingId) {
        await window.ShetiStorage.updateExpert(activeEditingId, payload);
        showToast('तज्ज्ञ माहिती यशस्वीरित्या अद्यतनित केली!', 'success');
      } else {
        await window.ShetiStorage.addExpert(payload);
        showToast('नवीन कृषी तज्ज्ञ यशस्वीरित्या जोडले गेले!', 'success');
      }

      closeModal();
      allExperts = await window.ShetiStorage.getExperts();
      renderAll();
      renderCropFilterChips();
    } catch (err) {
      console.error(err);
      showToast('जतन करताना अडचण आली: ' + err.message, 'error');
    }
  }

  function openDeleteConfirm(id) {
    const expert = allExperts.find((e) => e.id === id);
    if (!expert) return;

    activeDeletingId = id;
    els.deleteTargetName.textContent = `"${expert.nameMarathi}"`;
    els.deleteModal.classList.add('open');
  }

  async function handleConfirmDelete() {
    if (!activeDeletingId) return;
    try {
      await window.ShetiStorage.deleteExpert(activeDeletingId);
      showToast('तज्ज्ञ यशस्वीरित्या काढून टाकले.', 'success');
      els.deleteModal.classList.remove('open');
      activeDeletingId = null;

      allExperts = await window.ShetiStorage.getExperts();
      renderAll();
      renderCropFilterChips();
    } catch (err) {
      showToast('हटवताना अडचण आली: ' + err.message, 'error');
    }
  }

  async function handleToggleStatus(id) {
    const expert = allExperts.find((e) => e.id === id);
    if (!expert) return;

    const nextStatus =
      expert.status === 'active'
        ? 'busy'
        : expert.status === 'busy'
        ? 'on_leave'
        : 'active';

    try {
      await window.ShetiStorage.updateExpert(id, { status: nextStatus });
      allExperts = await window.ShetiStorage.getExperts();
      renderFilteredExperts();
      renderStats();
      showToast(`स्थिती बदलली: ${nextStatus.toUpperCase()}`, 'success');
    } catch (err) {
      showToast('स्थिती बदलताना अडचण: ' + err.message, 'error');
    }
  }

  function openViewDetails(id) {
    const expert = allExperts.find((e) => e.id === id);
    if (!expert) return;

    const cropBadges = (expert.supportedCropIds || [])
      .map((cropId) => {
        const crop = allCrops.find((c) => c.id === cropId);
        return crop
          ? `<span class="crop-badge" style="font-size:13px;padding:6px 12px">${crop.icon} ${crop.nameMarathi} (${crop.nameEnglish})</span>`
          : '';
      })
      .join(' ');

    els.detailsModalBody.innerHTML = `
      <div style="display:flex;align-items:center;gap:18px;margin-bottom:20px">
        <div class="expert-avatar" style="width:68px;height:68px;font-size:24px">
          ${escapeHtml(expert.initials || 'तज्ज्ञ')}
        </div>
        <div>
          <h2 style="font-size:20px;font-weight:800">${escapeHtml(expert.nameMarathi)}</h2>
          <div style="font-size:13px;color:var(--text-muted)">${escapeHtml(expert.nameEnglish || '')}</div>
          <div style="margin-top:6px">
            <span class="status-pill status-${expert.status || 'active'}">
              <span class="status-dot"></span>
              <span>${expert.status === 'active' ? 'उपलब्ध (Active)' : expert.status === 'busy' ? 'व्यस्त' : 'सुट्टीवर'}</span>
            </span>
          </div>
        </div>
      </div>

      <div style="background:var(--bg-page);padding:16px;border-radius:var(--radius-lg);margin-bottom:18px;border:1px solid var(--border)">
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:14px;font-size:13.5px">
          <div><strong style="color:var(--text-secondary)">शिक्षण:</strong><br>${escapeHtml(expert.qualificationMarathi)}</div>
          <div><strong style="color:var(--text-secondary)">तज्ज्ञता:</strong><br>${escapeHtml(expert.specialtyMarathi)}</div>
          <div><strong style="color:var(--text-secondary)">अनुभव:</strong><br>${expert.experienceYears} वर्षे</div>
          <div><strong style="color:var(--text-secondary)">शेतकरी रेटिंग:</strong><br>★ ${Number(expert.rating || 5).toFixed(1)} / 5.0</div>
          <div><strong style="color:var(--text-secondary)">स्थान / जिल्हा:</strong><br>${escapeHtml(expert.location || 'महाराष्ट्र')}</div>
          <div><strong style="color:var(--text-secondary)">संपर्क:</strong><br>${expert.phone ? `📞 ${escapeHtml(expert.phone)}` : 'उपलब्ध नाही'}</div>
        </div>
      </div>

      <div style="margin-bottom:18px">
        <div style="font-size:13px;font-weight:700;margin-bottom:8px;color:var(--primary)">सल्ला देणारी पिके (Supported Crops):</div>
        <div style="display:flex;flex-wrap:wrap;gap:8px">${cropBadges}</div>
      </div>

      ${
        expert.bioMarathi
          ? `
        <div style="margin-bottom:18px">
          <div style="font-size:13px;font-weight:700;margin-bottom:6px;color:var(--primary)">तज्ज्ञांची माहिती (Bio):</div>
          <div style="font-size:13.5px;color:var(--text-secondary);line-height:1.6;background:var(--bg-page);padding:12px;border-radius:var(--radius-md);border:1px solid var(--border)">
            ${escapeHtml(expert.bioMarathi)}
          </div>
        </div>
      `
          : ''
      }

      <div style="font-size:12px;color:var(--text-muted);border-top:1px solid var(--border);padding-top:12px">
        सिस्टम आयडी: <code>${expert.id}</code> • नोंदणी दिनांक: ${expert.registeredDate || 'N/A'} • पूर्ण झालेले सल्ले: ${(expert.consultationsCount || 0).toLocaleString()}
      </div>
    `;

    els.detailsModal.classList.add('open');
  }

  // --- Attach Click Handlers to Grid/Table Buttons ---
  function attachCardActions() {
    document.querySelectorAll('.btn-edit').forEach((btn) => {
      btn.onclick = () => openEditModal(btn.getAttribute('data-id'));
    });
    document.querySelectorAll('.btn-delete').forEach((btn) => {
      btn.onclick = () => openDeleteConfirm(btn.getAttribute('data-id'));
    });
    document.querySelectorAll('.btn-toggle-status').forEach((btn) => {
      btn.onclick = () => handleToggleStatus(btn.getAttribute('data-id'));
    });
    document.querySelectorAll('.btn-view').forEach((btn) => {
      btn.onclick = () => openViewDetails(btn.getAttribute('data-id'));
    });
  }

  // --- Event Listeners Setup ---
  function setupEventListeners() {
    // Add Expert button
    if (els.btnAddExpert) {
      els.btnAddExpert.addEventListener('click', openAddModal);
    }

    // Modal close
    if (els.btnCancelModal) els.btnCancelModal.addEventListener('click', closeModal);
    if (els.btnCloseModal) els.btnCloseModal.addEventListener('click', closeModal);

    // Form inputs for live preview
    [
      els.inputNameMarathi,
      els.inputNameEnglish,
      els.inputQualification,
      els.inputSpecialty,
      els.inputInitials,
      els.inputStatus,
    ].forEach((input) => {
      if (input) {
        input.addEventListener('input', updateFormLivePreview);
        input.addEventListener('change', updateFormLivePreview);
      }
    });

    // Form submit
    if (els.expertForm) {
      els.expertForm.addEventListener('submit', handleSaveExpert);
    }

    // Delete modal
    if (els.btnCancelDelete) {
      els.btnCancelDelete.addEventListener('click', () => {
        els.deleteModal.classList.remove('open');
        activeDeletingId = null;
      });
    }
    if (els.btnConfirmDelete) {
      els.btnConfirmDelete.addEventListener('click', handleConfirmDelete);
    }

    // Details modal close
    if (els.btnCloseDetails) {
      els.btnCloseDetails.addEventListener('click', () => {
        els.detailsModal.classList.remove('open');
      });
    }

    // Search input
    if (els.searchInput) {
      els.searchInput.addEventListener('input', (e) => {
        searchQuery = e.target.value;
        renderFilteredExperts();
      });
    }

    // Status filter
    if (els.statusFilterSelect) {
      els.statusFilterSelect.addEventListener('change', (e) => {
        selectedStatusFilter = e.target.value;
        renderFilteredExperts();
      });
    }

    // View mode switchers
    if (els.btnGridView && els.btnTableView) {
      els.btnGridView.addEventListener('click', () => {
        viewMode = 'grid';
        els.btnGridView.classList.add('active');
        els.btnTableView.classList.remove('active');
        renderFilteredExperts();
      });
      els.btnTableView.addEventListener('click', () => {
        viewMode = 'table';
        els.btnTableView.classList.add('active');
        els.btnGridView.classList.remove('active');
        renderFilteredExperts();
      });
    }

    // Export JSON
    if (els.btnExportJson) {
      els.btnExportJson.addEventListener('click', () => {
        const dataStr =
          'data:text/json;charset=utf-8,' +
          encodeURIComponent(JSON.stringify(allExperts, null, 2));
        const dlAnchor = document.createElement('a');
        dlAnchor.setAttribute('href', dataStr);
        dlAnchor.setAttribute('download', `shetivaidya_experts_${Date.now()}.json`);
        document.body.appendChild(dlAnchor);
        dlAnchor.click();
        dlAnchor.remove();
        showToast('JSON फाईल डाउनलोड झाली!', 'success');
      });
    }

    // Reset data
    if (els.btnResetData) {
      els.btnResetData.addEventListener('click', async () => {
        if (confirm('सर्व तज्ज्ञांची माहिती मूळ स्थितीवर रिसेट करायची आहे का?')) {
          await window.ShetiStorage.resetToSeed();
          allExperts = await window.ShetiStorage.getExperts();
          renderAll();
          renderCropFilterChips();
          showToast('मूळ तज्ज्ञ डेटा रिस्टोअर झाला!', 'success');
        }
      });
    }

    // Close modals on overlay backdrop click
    [els.expertModal, els.deleteModal, els.detailsModal].forEach((overlay) => {
      if (overlay) {
        overlay.addEventListener('click', (e) => {
          if (e.target === overlay) {
            overlay.classList.remove('open');
          }
        });
      }
    });
  }

  // --- Utility Functions ---
  function showToast(message, type = 'info') {
    if (!els.toastContainer) return;
    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    toast.innerHTML = `
      <span>${type === 'success' ? '✓' : type === 'error' ? '⚠️' : 'ℹ️'}</span>
      <span>${escapeHtml(message)}</span>
    `;
    els.toastContainer.appendChild(toast);
    setTimeout(() => {
      toast.style.opacity = '0';
      toast.style.transform = 'translateY(10px)';
      toast.style.transition = 'all 0.25s ease';
      setTimeout(() => toast.remove(), 250);
    }, 3200);
  }

  function escapeHtml(str) {
    if (!str) return '';
    return String(str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#039;');
  }

  // Initialize on DOM ready
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();

