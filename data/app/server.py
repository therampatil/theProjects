import os
import pandas as pd
from flask import Flask, request, jsonify, render_template, send_from_directory, redirect, url_for
import tom
import webbrowser

# Prevent tom-analytics from opening the browser on the server machine
webbrowser.open = lambda *args, **kwargs: None

app = Flask(__name__)

# Set the base directory to the project workspace root
BASE_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
UPLOAD_FOLDER = os.path.join(BASE_DIR, 'uploads')
os.makedirs(UPLOAD_FOLDER, exist_ok=True)

app.config['UPLOAD_FOLDER'] = UPLOAD_FOLDER

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/upload', methods=['POST'])
def upload_file():
    if 'file' not in request.files:
        return jsonify({'error': 'No file part in the request'}), 400
    
    file = request.files['file']
    if file.filename == '':
        return jsonify({'error': 'No selected file'}), 400
    
    if not file.filename.endswith('.csv'):
        return jsonify({'error': 'Only CSV files are supported'}), 400

    try:
        # Save file to upload directory
        filepath = os.path.join(app.config['UPLOAD_FOLDER'], file.filename)
        file.save(filepath)
        
        # Load CSV using pandas
        df = pd.read_csv(filepath)
        
        # Set the active dataframe and path in tom-analytics state
        tom.set_active_df(df, filepath)
        
        # Run describe() to generate the full automated report in the workspace root
        # We temporarily change the working directory to the workspace root 
        # so tom-analytics generates the report folder in the correct place.
        original_cwd = os.getcwd()
        os.chdir(BASE_DIR)
        try:
            tom.describe()
        finally:
            os.chdir(original_cwd)
            
        # Return success with the URL to the report
        return jsonify({
            'success': True,
            'filename': file.filename,
            'report_url': '/tom_report/report.html'
        })
        
    except Exception as e:
        return jsonify({'error': f'Failed to process file: {str(e)}'}), 500

@app.route('/tom_report/<path:filename>')
def serve_report(filename):
    report_dir = os.path.join(BASE_DIR, 'tom_report')
    return send_from_directory(report_dir, filename)

if __name__ == '__main__':
    # Run the server on port 5000
    app.run(debug=True, port=5000)
