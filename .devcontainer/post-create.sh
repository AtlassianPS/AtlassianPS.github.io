#!/usr/bin/env sh

# Use Ruby 3.3 for Jekyll

# Install the version of Bundler specified in the Gemfile.lock
if [ -f Gemfile.lock ] && grep "BUNDLED WITH" Gemfile.lock > /dev/null; then
  cat Gemfile.lock | tail -n 2 | grep -C2 "BUNDLED WITH" | tail -n 1 | xargs gem install bundler -v
fi

# If there's a Gemfile, then run `bundle install`
# It's assumed that the Gemfile will install jekyll too
if [ -f Gemfile ]; then
  bundle install
fi

# Module pages come from each module's latest release
bash .github/scripts/fetch-modules.sh || exit 1

# Search needs an index of the built site.
# It is built once here; run `npx pagefind --site _site` again to search new content.
npm ci || exit 1
bundle exec jekyll build || exit 1
npx pagefind --site _site || exit 1

bundle exec jekyll serve --force-polling
