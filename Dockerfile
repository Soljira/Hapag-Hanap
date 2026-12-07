FROM php:8.2-apache

# PHP extensions the app uses (PDO + mysqli for MySQL/MariaDB)
RUN docker-php-ext-install mysqli pdo pdo_mysql

# Allow larger profile-picture uploads
COPY docker/php.ini /usr/local/etc/php/conf.d/hapaghanap.ini

COPY . /var/www/html/

# Profile pictures are saved here; it must be writable by Apache
RUN mkdir -p /var/www/html/images/uploads \
    && chown -R www-data:www-data /var/www/html/images/uploads
