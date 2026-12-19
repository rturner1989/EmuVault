FROM ruby:3.4.13

RUN apt-get update && \
    apt-get install -y curl gnupg build-essential libpq-dev

# Install Node.js 22.x (LTS)
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get install -y nodejs

# Install Yarn
RUN curl -fsSL https://dl.yarnpkg.com/debian/pubkey.gpg | gpg --dearmor -o /usr/share/keyrings/yarnkey.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/yarnkey.gpg] https://dl.yarnpkg.com/debian/ stable main" | tee /etc/apt/sources.list.d/yarn.list && \
    apt-get update && \
    apt-get install -y yarn

WORKDIR /emu-vault

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY package.json yarn.lock .npmrc ./
RUN yarn install

RUN yarn global add esbuild

# Install Playwright Chromium for system tests
RUN npx playwright install chromium --with-deps

COPY . .

COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh

ENTRYPOINT ["entrypoint.sh"]

EXPOSE 3000

CMD ["./bin/dev"]
