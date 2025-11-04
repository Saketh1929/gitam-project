from flask import Flask, render_template, request, redirect, url_for, session, flash
import psycopg2
from psycopg2.extras import RealDictCursor
from werkzeug.security import generate_password_hash, check_password_hash
import os
import random

# Define the absolute path to the project directory
project_dir = os.path.abspath(os.path.dirname(__file__))
# Define the absolute path to the templates folder
template_folder = os.path.join(project_dir, 'templates')

# Initialize Flask with the explicit template folder path
app = Flask(__name__, template_folder=template_folder)
app.secret_key = 'a-new-secret-key-for-gitam-app'

# --- Database Configuration ---
DATABASE_CONFIG = {
    'host': 'localhost',
    'database': 'course_registration',
    'user': 'postgres',
    'password': 'postgres'  # IMPORTANT: Change this to your PostgreSQL password
}

def get_db_connection():
    """Establishes a connection to the database."""
    try:
        conn = psycopg2.connect(**DATABASE_CONFIG)
        return conn
    except psycopg2.Error as e:
        print(f"Database connection error: {e}")
        return None

# --- Main Routes ---
@app.route('/')
def index():
    if 'user_id' in session:
        return redirect(url_for('dashboard'))
    return redirect(url_for('login'))

@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        username = request.form['username']
        password = request.form['password']
        
        conn = get_db_connection()
        if not conn:
            flash('Database connection failed.', 'error')
            return render_template('login.html')
            
        try:
            cur = conn.cursor(cursor_factory=RealDictCursor)
            cur.execute("SELECT * FROM students WHERE username = %s", (username,))
            user = cur.fetchone()
            
            if not user:
                password_hash = generate_password_hash(password)
                cur.execute(
                    "INSERT INTO students (student_id, username, password_hash, name) VALUES (%s, %s, %s, %s) RETURNING id",
                    (username, username, password_hash, f"Student_{username}")
                )
                user_id = cur.fetchone()['id']
                conn.commit()
            elif check_password_hash(user['password_hash'], password):
                user_id = user['id']
            else:
                flash('Invalid username or password.', 'error')
                return render_template('login.html')

            session['user_id'] = user_id
            session['username'] = username
            return redirect(url_for('dashboard'))

        except psycopg2.Error as e:
            flash(f'An error occurred: {e}', 'error')
        finally:
            conn.close()

    return render_template('login.html')

@app.route('/logout')
def logout():
    session.clear()
    flash('You have been logged out.', 'success')
    return redirect(url_for('login'))

@app.route('/dashboard')
def dashboard():
    if 'user_id' not in session:
        return redirect(url_for('login'))
    
    conn = get_db_connection()
    stats = {'enrolled_count': 0, 'total_credits': 0}
    student_info = {}
    
    if conn:
        try:
            cur = conn.cursor(cursor_factory=RealDictCursor)
            cur.execute("SELECT name, username FROM students WHERE id = %s", (session['user_id'],))
            student_info = cur.fetchone()

            cur.execute("""
                SELECT 
                    COUNT(e.id) as enrolled_count, 
                    COALESCE(SUM(c.credits), 0) as total_credits
                FROM enrollments e
                JOIN courses c ON e.course_code = c.course_code
                WHERE e.student_id = %s
            """, (session['user_id'],))
            result = cur.fetchone()
            if result:
                stats = result
        finally:
            conn.close()
            
    return render_template('dashboard.html', 
                         student=student_info, 
                         **stats)

# --- THIS IS THE ROUTE THAT WAS LIKELY MISSING OR INCORRECT ---
@app.route('/semester/<int:semester_id>')
def semester_courses(semester_id):
    if 'user_id' not in session:
        return redirect(url_for('login'))
        
    conn = get_db_connection()
    courses, faculty_data, enrollments = [], {}, []
    if conn:
        try:
            cur = conn.cursor(cursor_factory=RealDictCursor)
            cur.execute("SELECT * FROM courses WHERE semester = %s ORDER BY course_code", (semester_id,))
            courses = cur.fetchall()
            for course in courses:
                cur.execute("SELECT name, room, schedule FROM faculty WHERE course_code = %s", (course['course_code'],))
                faculty_data[course['course_code']] = cur.fetchall()
            cur.execute("SELECT course_code, faculty_name FROM enrollments WHERE student_id = %s", (session['user_id'],))
            enrollments = cur.fetchall()
        finally:
            conn.close()
            
    return render_template('courses.html',
                         semester=semester_id,
                         courses=courses,
                         faculty_data=faculty_data,
                         enrollments=enrollments,
                         username=session.get('username'))

@app.route('/enroll', methods=['POST'])
def enroll():
    if 'user_id' not in session:
        return redirect(url_for('login'))
    
    # (Enrollment logic remains the same)
    course_code = request.form['course_code']
    faculty_name = request.form['faculty_name']
    
    conn = get_db_connection()
    if conn:
        try:
            cur = conn.cursor(cursor_factory=RealDictCursor)
            cur.execute("SELECT schedule FROM faculty WHERE course_code = %s AND name = %s", (course_code, faculty_name))
            new_schedule_result = cur.fetchone()
            if not new_schedule_result:
                flash('Selected faculty not found.', 'error')
                return redirect(request.referrer)
            new_schedule = set(new_schedule_result['schedule'])
            
            cur.execute("""
                SELECT f.schedule FROM enrollments e
                JOIN faculty f ON e.course_code = f.course_code AND e.faculty_name = f.name
                WHERE e.student_id = %s
            """, (session['user_id'],))
            enrolled_schedules = cur.fetchall()

            for enrolled in enrolled_schedules:
                if not new_schedule.isdisjoint(enrolled['schedule']):
                    flash(f'Scheduling conflict detected for course {course_code}!', 'error')
                    return redirect(request.referrer)
            
            cur.execute(
                "INSERT INTO enrollments (student_id, course_code, faculty_name) VALUES (%s, %s, %s)",
                (session['user_id'], course_code, faculty_name)
            )
            conn.commit()
            flash(f'Successfully enrolled in {course_code}!', 'success')
            
        except psycopg2.IntegrityError:
            conn.rollback()
            flash(f'You are already enrolled in {course_code}.', 'warning')
        finally:
            conn.close()
            
    return redirect(request.referrer)

@app.route('/unenroll', methods=['POST'])
def unenroll():
    if 'user_id' not in session:
        return redirect(url_for('login'))
    
    course_code = request.form['course_code']
    conn = get_db_connection()
    if conn:
        try:
            cur = conn.cursor()
            cur.execute("DELETE FROM enrollments WHERE student_id = %s AND course_code = %s", (session['user_id'], course_code))
            conn.commit()
            flash(f'Successfully unenrolled from {course_code}.', 'success')
        finally:
            conn.close()
            
    return redirect(request.referrer)

@app.route('/timetable')
def timetable():
    if 'user_id' not in session:
        return redirect(url_for('login'))
        
    conn = get_db_connection()
    enrollments = []
    if conn:
        try:
            cur = conn.cursor(cursor_factory=RealDictCursor)
            cur.execute("""
                SELECT e.course_code, c.course_name, e.faculty_name, f.room, f.schedule
                FROM enrollments e
                JOIN courses c ON e.course_code = c.course_code
                JOIN faculty f ON e.course_code = f.course_code AND e.faculty_name = f.name
                WHERE e.student_id = %s
            """, (session['user_id'],))
            enrollments = cur.fetchall()
        finally:
            conn.close()
            
    return render_template('timetable.html',
                         enrollments=enrollments,
                         username=session.get('username'))

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)