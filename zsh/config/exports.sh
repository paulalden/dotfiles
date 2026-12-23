################################################################################
# Exported Variables
################################################################################

# Build PATH once (last entry has highest priority). Versioned Homebrew
# formula paths carry the (N-/) glob qualifier: if a version bump removes the
# directory, the entry silently drops out instead of lingering as a dead PATH
# segment until someone notices.
path=(
  /opt/homebrew/opt/openssl@3.5/bin(N-/)
  /opt/homebrew/opt/rustup/bin
  /opt/homebrew/bin
  /opt/homebrew/sbin
  /opt/homebrew/opt/python@3.9/bin(N-/)
  /opt/homebrew/opt/yarn/bin
  /opt/homebrew/opt/postgresql@15/bin(N-/)
  $HOME/.asdf/shims
  $HOME/.local/scripts
  $HOME/.local/bin
  $HOME/.bin
  /usr/local/bin
  ./bin/
  $path
)

export LIBRARY_PATH=$LIBRARY_PATH:/opt/homebrew/opt/zstd/lib/ # Fix for MySQL2 gem not compiling
export CXX=/usr/bin/clang++

# You may need to manually set your language environment
export LANG=en_GB.UTF-8

# Disable homebrew post-install messages
export HOMEBREW_NO_ENV_HINTS=1

# Skip upgrade/install confirmation prompts (Ask mode is default in Homebrew 6+)
export HOMEBREW_NO_ASK=1

# Skip tap-trust warnings for installed taps
export HOMEBREW_NO_REQUIRE_TAP_TRUST=1

# Preferred programs
export EDITOR=nvim
export TERMINAL=kitty
export MANPAGER='nvim +Man!'

# Mobile app
export NODE_ENV=development

# Increase the function nesting limit to 100 or higher
export FUNCNEST=100

# Cap esana's parallel test jobs so one run can't fill all 12 cores
export ESANA_TEST_JOBS=4

export COLORTERM=truecolor

export RUBY_CONFIGURE_OPTS="--with-openssl-dir=/opt/homebrew/opt/openssl@3"
