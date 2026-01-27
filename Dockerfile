# Use an official lightweight Python image.
# https://hub.docker.com/_/python
FROM python:3.9-slim

# Set environment variables to optimize Python execution in Docker
# - PYTHONDONTWRITEBYTECODE: Prevents Python from writing pyc files to disc
# - PYTHONUNBUFFERED: Ensures logs are streamed to console immediately
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Set the working directory in the container
WORKDIR /app

# Install system dependencies
# - build-essential: often needed for compiling Python packages
# - curl: useful for healthchecks
RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy the requirements file into the container
COPY requirements.txt .

# Install dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of the application code
COPY . .

# Expose the port Streamlit runs on
EXPOSE 8501

# Healthcheck to ensure the app is running
HEALTHCHECK CMD curl --fail http://localhost:8501/_stcore/health || exit 1

# Command to run the application
# server.address=0.0.0.0 is crucial for Docker networking
CMD ["streamlit", "run", "app.py", "--server.port=8501", "--server.address=0.0.0.0"]
