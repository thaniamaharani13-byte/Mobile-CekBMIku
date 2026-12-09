FROM php:8.3-fpm

ENV COMPOSER_ALLOW_SUPERUSER=1

# Ekstensi PHP yang dibutuhkan Laravel + MySQL.
RUN apt-get update && apt-get install -y --no-install-recommends \
        git unzip curl \
        libzip-dev libpng-dev libonig-dev libxml2-dev libicu-dev \
    && docker-php-ext-install pdo_mysql mbstring zip bcmath intl gd opcache pcntl \
    && rm -rf /var/lib/apt/lists/*

# Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html
