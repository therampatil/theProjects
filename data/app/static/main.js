document.addEventListener('DOMContentLoaded', () => {
    const dropzone = document.getElementById('dropzone');
    const fileInput = document.getElementById('fileInput');
    const browseBtn = document.getElementById('browseBtn');
    
    const landingView = document.getElementById('landingView');
    const loadingView = document.getElementById('loadingView');
    const reportView = document.getElementById('reportView');
    
    const reportIframe = document.getElementById('reportIframe');
    const navFilename = document.getElementById('navFilename');
    const newUploadBtn = document.getElementById('newUploadBtn');
    
    // Checklist Stages
    const stages = [
        document.getElementById('stage1'),
        document.getElementById('stage2'),
        document.getElementById('stage3'),
        document.getElementById('stage4'),
        document.getElementById('stage5')
    ];

    // Prevent default drag behaviors on the whole window to stop browser from opening files
    window.addEventListener('dragover', (e) => e.preventDefault());
    window.addEventListener('drop', (e) => e.preventDefault());

    // Drag-and-drop Events
    ['dragenter', 'dragover'].forEach(eventName => {
        dropzone.addEventListener(eventName, (e) => {
            e.preventDefault();
            e.stopPropagation();
            dropzone.classList.add('dragover');
        }, false);
    });

    ['dragleave', 'drop'].forEach(eventName => {
        dropzone.addEventListener(eventName, (e) => {
            e.preventDefault();
            e.stopPropagation();
            dropzone.classList.remove('dragover');
        }, false);
    });

    dropzone.addEventListener('drop', (e) => {
        const dt = e.dataTransfer;
        const files = dt.files;
        if (files.length > 0) {
            handleFile(files[0]);
        }
    });

    // Browse Button Events
    browseBtn.addEventListener('click', () => {
        fileInput.click();
    });

    fileInput.addEventListener('change', (e) => {
        if (e.target.files.length > 0) {
            handleFile(e.target.files[0]);
        }
    });

    // Main file handler
    function handleFile(file) {
        if (!file.name.endsWith('.csv')) {
            alert('⚠️ Error: Only CSV files are supported!');
            return;
        }

        // 1. Show Loading State
        landingView.classList.add('hidden');
        loadingView.classList.remove('hidden');
        resetProgressChecklist();

        // 2. Animate progress checklist steps dynamically
        animateProgressChecklist(file);
    }

    // Reset Checklist
    function resetProgressChecklist() {
        stages.forEach((stage, idx) => {
            stage.className = 'checklist-item';
            if (idx === 0) stage.classList.add('active');
        });
    }

    // Simulates an extremely premium loading experience tied with the upload request
    function animateProgressChecklist(file) {
        const formData = new FormData();
        formData.append('file', file);

        // Stage 1: Uploading CSV (Instantly active, complete in 1s)
        setTimeout(() => {
            completeStage(0);
            activateStage(1); // Ingestion & preprocessing
            
            // Stage 2: Ingestion & Preprocessing (complete in 1.8s)
            setTimeout(() => {
                completeStage(1);
                activateStage(2); // Statistical engine

                // Stage 3: Statistical engine (complete in 2.6s)
                setTimeout(() => {
                    completeStage(2);
                    activateStage(3); // Visualizations

                    // Now fire the actual fetch request in the background
                    // This ensures the visual loading state matches the heavy work
                    uploadToServer(formData, file.name);

                }, 800);
            }, 800);
        }, 1000);
    }

    function activateStage(idx) {
        if (stages[idx]) {
            stages[idx].classList.add('active');
        }
    }

    function completeStage(idx) {
        if (stages[idx]) {
            stages[idx].classList.remove('active');
            stages[idx].classList.add('completed');
        }
    }

    function uploadToServer(formData, filename) {
        fetch('/upload', {
            method: 'POST',
            body: formData
        })
        .then(response => {
            if (!response.ok) {
                return response.json().then(err => { throw new Error(err.error || 'Server error'); });
            }
            return response.json();
        })
        .then(data => {
            // Stage 4: Visualizations done
            completeStage(3);
            activateStage(4); // Finalizing assembly

            setTimeout(() => {
                // Stage 5: Assembly done
                completeStage(4);

                setTimeout(() => {
                    // 3. Display Report Screen
                    navFilename.textContent = filename;
                    // Append random query parameter to prevent browser cache from loading old reports
                    reportIframe.src = data.report_url + '?t=' + new Date().getTime();
                    
                    loadingView.classList.add('hidden');
                    reportView.classList.remove('hidden');
                }, 600);

            }, 800);
        })
        .catch(err => {
            console.error(err);
            alert('❌ Analysis Failed: ' + err.message);
            // Revert back to upload page
            loadingView.classList.add('hidden');
            landingView.classList.remove('hidden');
        });
    }

    // New Upload / Reset Handler
    newUploadBtn.addEventListener('click', () => {
        // Reset inputs
        fileInput.value = '';
        reportIframe.src = '';
        
        // Change views
        reportView.classList.add('hidden');
        landingView.classList.remove('hidden');
    });
});
