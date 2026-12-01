FROM ruby:3.4.13

# libpq-dev: pg gem, libyaml-dev: psych, build-essential: native extensions.
# nodejs: JS runtime for terser (asset minification) during assets:precompile;
# goes away when tailwind-redesign moves JavaScript to importmap.
RUN apt-get update -qq \
  && apt-get install -y --no-install-recommends build-essential libpq-dev libyaml-dev nodejs \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /web
ENV DB_HOST=db

COPY Gemfile Gemfile.lock .ruby-version /web/
RUN bundle install

COPY . /web

EXPOSE 3000
CMD ["bin/rails", "server", "-b", "0.0.0.0"]
