# syntax=docker/dockerfile:1.6

FROM php:8.2-fpm-bullseye AS app

# System deps for Laravel + media tooling (FFmpeg/Sox) for call recordings
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        git \
        unzip \
        curl \
        libzip-dev \
        libicu-dev \
        libpng-dev \
        libjpeg-dev \
        libwebp-dev \
        libfreetype6-dev \
        libonig-dev \
        libssl-dev \
        libxml2-dev \
        ffmpeg \
        sox \
        supervisor \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j"$(nproc)" \
        bcmath \
        exif \
        intl \
        pcntl \
        pdo_mysql \
        sockets \
        zip \
    && rm -rf /var/lib/apt/lists/*

# Install Composer from the official image
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# Copy the entire application (the repo is expected to hold your Laravel code)
COPY . .

# Install PHP dependencies if a composer.json exists
RUN if [ -f composer.json ]; then composer install --no-dev --prefer-dist --no-progress --no-interaction; fi

# Ensure Laravel writable directories exist before runtime mounts
RUN mkdir -p storage/framework/{cache,sessions,views} storage/app/public bootstrap/cache \
    && chown -R www-data:www-data storage bootstrap/cache

EXPOSE 9000
CMD ["php-fpm"]
