# ─────────────────────────────────────────────────────────────
#  Dockerfile — CWL DevOps Internship Assignment | Task 2
#  Serves a custom index.html via nginx on port 8000 (mapped)
# ─────────────────────────────────────────────────────────────

# Use the official lightweight nginx image based on Alpine Linux
FROM nginx:alpine

# Remove the default nginx welcome page
RUN rm -rf /usr/share/nginx/html/*

# Copy our custom index.html into the nginx web root
COPY index.html /usr/share/nginx/html/index.html

# Expose port 80 inside the container
# (we map host port 8000 → container port 80 at runtime)
EXPOSE 80

# Start nginx in the foreground (required for Docker)
CMD ["nginx", "-g", "daemon off;"]
