###############################################################################
# Frontend Dockerfile - Nginx serving static frontend files
###############################################################################

# Use official Nginx Alpine image (lightweight)
FROM nginx:1.25-alpine

# Remove default Nginx configuration
RUN rm /etc/nginx/conf.d/default.conf

# Copy custom Nginx configuration
COPY nginx.conf /etc/nginx/conf.d/

# Copy frontend files from project root
# The frontend consists of HTML, CSS, and JavaScript files
COPY ../frontend/templates/ /usr/share/nginx/html/
COPY ../frontend/static/ /usr/share/nginx/html/static/ 2>/dev/null || true

# Create directory for Nginx cache
RUN mkdir -p /var/cache/nginx /var/log/nginx && \
    chown -R nginx:nginx /var/cache/nginx /var/log/nginx

# Expose port 80 for HTTP traffic
EXPOSE 80

# Start Nginx in foreground (daemon off for Docker)
CMD ["nginx", "-g", "daemon off;"]
