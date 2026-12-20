# Setup and Build

Use Ruby 3.1 or later. In a cloned checkout:

```sh
gem build egg-timer-ruby.gemspec
gem install --local ./egg-timer-ruby-0.1.0.gem
egg-timer-ruby presets
```

The gem is not on RubyGems. For Bundler projects, add `gem "egg-timer-ruby", git: "https://github.com/sumoward/egg-timer-ruby.git", require: "egg_timer"` and run `bundle install`. For development, run `bundle install` followed by `bundle exec rake test`.
