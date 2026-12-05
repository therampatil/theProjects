/**
 * ShetiVaidya (शेतीवैद्य) Admin Dashboard
 * Storage Layer with REST API + LocalStorage Fallback
 */

(function () {
  const STORAGE_KEY = 'shetivaidya_admin_experts_v1';
  let isApiOnline = null;

  async function checkApiAvailability() {
    if (isApiOnline !== null) return isApiOnline;
    try {
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 1200);
      const res = await fetch('/api/crops', { signal: controller.signal });
      clearTimeout(timeoutId);
      isApiOnline = res.ok;
    } catch (_) {
      isApiOnline = false;
    }
    return isApiOnline;
  }

  function getLocalExperts() {
    try {
      const stored = localStorage.getItem(STORAGE_KEY);
      if (stored) {
        const parsed = JSON.parse(stored);
        if (Array.isArray(parsed) && parsed.length > 0) return parsed;
      }
    } catch (e) {
      console.warn('LocalStorage read error:', e);
    }
    const seed = (window.SHETI_DATA && window.SHETI_DATA.initialExperts) || [];
    setLocalExperts(seed);
    return seed;
  }

  function setLocalExperts(experts) {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(experts));
    } catch (e) {
      console.error('LocalStorage write error:', e);
    }
  }

  const Storage = {
    async isUsingApi() {
      return await checkApiAvailability();
    },

    async getCrops() {
      const hasApi = await checkApiAvailability();
      if (hasApi) {
        try {
          const res = await fetch('/api/crops');
          if (res.ok) return await res.json();
        } catch (e) {
          console.warn('API getCrops error, falling back:', e);
        }
      }
      return (window.SHETI_DATA && window.SHETI_DATA.crops) || [];
    },

    async getExperts() {
      const hasApi = await checkApiAvailability();
      if (hasApi) {
        try {
          const res = await fetch('/api/experts');
          if (res.ok) return await res.json();
        } catch (e) {
          console.warn('API getExperts error, falling back:', e);
        }
      }
      return getLocalExperts();
    },

    async addExpert(data) {
      const hasApi = await checkApiAvailability();
      if (hasApi) {
        try {
          const res = await fetch('/api/experts', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data),
          });
          if (res.ok) return await res.json();
        } catch (e) {
          console.warn('API addExpert error, falling back:', e);
        }
      }

      // Local storage fallback
      const current = getLocalExperts();
      const newExpert = {
        id: `exp_${Date.now()}`,
        nameMarathi: data.nameMarathi.trim(),
        nameEnglish: data.nameEnglish ? data.nameEnglish.trim() : '',
        qualificationMarathi: data.qualificationMarathi.trim(),
        specialtyMarathi: data.specialtyMarathi.trim(),
        experienceYears: Number(data.experienceYears) || 1,
        rating: Number(data.rating) || 5.0,
        initials: data.initials || Storage.generateInitials(data.nameMarathi),
        supportedCropIds: Array.isArray(data.supportedCropIds)
          ? data.supportedCropIds
          : [],
        phone: data.phone ? data.phone.trim() : '',
        email: data.email ? data.email.trim() : '',
        location: data.location ? data.location.trim() : '',
        status: data.status || 'active',
        consultationsCount: Number(data.consultationsCount) || 0,
        registeredDate:
          data.registeredDate || new Date().toISOString().split('T')[0],
        bioMarathi: data.bioMarathi ? data.bioMarathi.trim() : '',
      };
      current.unshift(newExpert);
      setLocalExperts(current);
      return newExpert;
    },

    async updateExpert(id, data) {
      const hasApi = await checkApiAvailability();
      if (hasApi) {
        try {
          const res = await fetch(`/api/experts/${encodeURIComponent(id)}`, {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data),
          });
          if (res.ok) return await res.json();
        } catch (e) {
          console.warn('API updateExpert error, falling back:', e);
        }
      }

      const current = getLocalExperts();
      const index = current.findIndex((item) => item.id === id);
      if (index === -1) throw new Error('Expert not found');

      current[index] = {
        ...current[index],
        ...data,
        nameMarathi: data.nameMarathi ? data.nameMarathi.trim() : current[index].nameMarathi,
        qualificationMarathi: data.qualificationMarathi
          ? data.qualificationMarathi.trim()
          : current[index].qualificationMarathi,
        specialtyMarathi: data.specialtyMarathi
          ? data.specialtyMarathi.trim()
          : current[index].specialtyMarathi,
        experienceYears: Number(data.experienceYears) || current[index].experienceYears,
        initials: data.initials || current[index].initials,
        supportedCropIds: Array.isArray(data.supportedCropIds)
          ? data.supportedCropIds
          : current[index].supportedCropIds,
      };

      setLocalExperts(current);
      return current[index];
    },

    async deleteExpert(id) {
      const hasApi = await checkApiAvailability();
      if (hasApi) {
        try {
          const res = await fetch(`/api/experts/${encodeURIComponent(id)}`, {
            method: 'DELETE',
          });
          if (res.ok) return true;
        } catch (e) {
          console.warn('API deleteExpert error, falling back:', e);
        }
      }

      const current = getLocalExperts();
      const filtered = current.filter((item) => item.id !== id);
      setLocalExperts(filtered);
      return true;
    },

    async resetToSeed() {
      const hasApi = await checkApiAvailability();
      if (hasApi) {
        try {
          const res = await fetch('/api/reset', { method: 'POST' });
          if (res.ok) return await res.json();
        } catch (e) {
          console.warn('API reset error, falling back:', e);
        }
      }
      const seed = (window.SHETI_DATA && window.SHETI_DATA.initialExperts) || [];
      setLocalExperts(seed);
      return seed;
    },

    generateInitials(name) {
      if (!name) return 'तज्ज्ञ';
      const clean = name.replace(/^(तज्ज्ञ|डॉ\.|प्रा\.|श्री\.|सौ\.)\s*/, '').trim();
      const parts = clean.split(/\s+/);
      if (parts.length >= 2) {
        return (parts[0].slice(0, 2) + parts[1].slice(0, 2)).trim();
      }
      return clean.slice(0, 3);
    },
  };

  window.ShetiStorage = Storage;
})();

