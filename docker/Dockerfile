FROM wordpress:6.4-apache

# Install PHP extensions required by WordPress
RUN docker-php-ext-install \
    mysqli \
    gd \
    zip \
    curl

# Enable Apache modules
RUN a2enmod rewrite headers ssl

# Copy WordPress configuration template
COPY wordpress/wp-config.php /usr/local/bin/generate-wp-config.sh

# Install common utilities
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    git \
    && rm -rf /var/lib/apt/lists/*

# Create directories for WordPress
RUN mkdir -p /var/www/html/wp-content/uploads && \
    chown -R www-data:www-data /var/www/html

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
  CMD curl -f http://localhost/ || exit 1

# Expose ports
EXPOSE 80 443

# Start Apache
CMD ["apache2-foreground"]
