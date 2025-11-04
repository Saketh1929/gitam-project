#!/usr/bin/env python3
"""GITAM Course Registration - Automated macOS Setup"""

import os
import sys
import subprocess
import platform
from pathlib import Path

# --- Helper Functions for printing status ---
def print_header(title):
    print("\n" + "="*60 + f"\n {title}\n" + "="*60)

def print_step(message):
    print(f"\n🔸 {message}")

def print_success(message):
    print(f"✅ {message}")

def print_error(message):
    print(f"❌ {message}")

def run_command(command, description):
    """Runs a shell command and reports status."""
    print_step(f"{description}...")
    try:
        subprocess.run(command, shell=True, check=True, capture_output=True, text=True)
        print_success(f"{description} completed.")
        return True
    except subprocess.CalledProcessError as e:
        print_error(f"{description} failed.\nError: {e.stderr.strip()}")
        return False

# --- Setup Steps ---
def check_system():
    """Ensures the script is running on macOS."""
    print_header("1. SYSTEM CHECK")
    if platform.system() != "Darwin":
        print_error("This script is for macOS only. Please follow manual setup instructions.")
        return False
    print_success("macOS detected.")
    return True

def install_dependencies():
    """Installs Homebrew, Python, and PostgreSQL."""
    print_header("2. INSTALLING DEPENDENCIES")
    if subprocess.run("which brew", shell=True, capture_output=True).returncode != 0:
        if not run_command('/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"', "Installing Homebrew"):
            return False
    else:
        print_success("Homebrew is already installed.")
    
    return run_command("brew install python postgresql", "Installing Python & PostgreSQL with Homebrew")

def setup_database():
    """Starts PostgreSQL, creates the database, and runs the schema script."""
    print_header("3. DATABASE SETUP")
    if not run_command("brew services start postgresql", "Starting PostgreSQL service"):
        print("Note: PostgreSQL might have already been running.")
    
    if not Path("schema.sql").exists():
        print_error("`schema.sql` file not found in this directory.")
        return False
        
    run_command("dropdb --if-exists course_registration", "Dropping existing database (if any)")
    if not run_command("createdb course_registration", "Creating 'course_registration' database"):
        return False
    return run_command("psql course_registration -f schema.sql", "Populating database from schema.sql")

def setup_python_env():
    """Creates a virtual environment and installs packages."""
    print_header("4. PYTHON ENVIRONMENT SETUP")
    if not Path("requirements.txt").exists():
        print_error("`requirements.txt` file not found.")
        return False
    if not run_command("python3 -m venv venv", "Creating virtual environment 'venv'"):
        return False
    return run_command("./venv/bin/pip install -r requirements.txt", "Installing Python packages")

def final_instructions():
    """Prints the final message with instructions on how to run the app."""
    print_header("🎉 SETUP COMPLETE!")
    print("""
Your development environment is ready.

To start the web application, follow these steps:

1. Activate the virtual environment:
   source venv/bin/activate

2. Run the application:
   python gitam_app.py

3. Open your browser and go to:
   http://localhost:5000

Enjoy the application!
""")

# --- Main Execution ---
def main():
    if not check_system(): return
    if not install_dependencies(): return
    if not setup_database(): return
    if not setup_python_env(): return
    final_instructions()

if __name__ == "__main__":
    main()