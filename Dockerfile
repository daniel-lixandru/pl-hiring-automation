FROM ruby:3.3-slim

ENV RAILS_ENV=production \
    BUNDLE_WITHOUT="development:test" \
    RAILS_LOG_TO_STDOUT=1 \
    RAILS_SERVE_STATIC_FILES=1

WORKDIR /app

# System deps. No Node/Yarn: this app uses importmap (no JS bundler) and
# tailwindcss-rails (standalone binary). libpq-dev is needed to build the pg gem.
RUN apt-get update && apt-get install -y --no-install-recommends \
      build-essential \
      libpq-dev \
      libyaml-dev \
      pkg-config \
      postgresql-client \
      git \
  && rm -rf /var/lib/apt/lists/*

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .

# Precompile assets (Tailwind build + Propshaft). The dummy secret lets this run
# at build time without the real RAILS_MASTER_KEY / SECRET_KEY_BASE.
RUN SECRET_KEY_BASE_DUMMY=1 bundle exec rails assets:precompile

EXPOSE 3000

# Apply migrations on boot, then start Puma bound to Railway's $PORT.
CMD ["sh", "-c", "bundle exec rails db:prepare && bundle exec rails server -b 0.0.0.0 -p ${PORT:-3000}"]
