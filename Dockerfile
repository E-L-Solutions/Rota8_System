FROM ruby:3.2

RUN apt-get update -qq && apt-get install -y \
    build-essential \
    curl \
    libsqlite3-dev \
    sqlite3

RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - \
 && apt-get install -y nodejs

RUN curl -sS https://dl.yarnpkg.com/debian/pubkey.gpg | apt-key add - \
 && echo "deb https://dl.yarnpkg.com/debian/ stable main" | tee /etc/apt/sources.list.d/yarn.list \
 && apt-get update && apt-get install -y yarn

WORKDIR /app

COPY Gemfile* /app/
RUN bundle install

COPY package.json yarn.lock /app/
RUN yarn install

COPY . /app

CMD ["rails", "server", "-b", "0.0.0.0"]
