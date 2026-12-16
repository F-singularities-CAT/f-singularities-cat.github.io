# frozen_string_literal: true

# After a root build: bundle exec ruby scripts/preview.rb [_site]
# Open _preview/index.html directly. Only _site belongs in a Pages deployment.
require "fileutils"
require "json"
require "pathname"
require "tmpdir"
require "uri"

SOURCE = Pathname.new(ARGV.fetch(0, "_site")).expand_path
OUTPUT = SOURCE.dirname + "_preview"
NOTICE = <<~TEXT
  Generated F-singularities CAT offline preview
  Open index.html in your browser. Leave the other files beside it.
  Edit the source repository and rebuild to change this preview.
  Running scripts/preview.rb replaces this entire directory.
TEXT

abort "Build the site first." unless (SOURCE + "index.html").file? && (SOURCE + "search-index.json").file?
abort "Invalid source directory." if SOURCE.symlink? || SOURCE == OUTPUT
entries = SOURCE.glob("**/*", File::FNM_DOTMATCH)
abort "The preview source must not contain symlinks." if entries.any?(&:symlink?)
INDEX = JSON.parse((SOURCE + "search-index.json").read(encoding: "UTF-8"))
unless INDEX.any? { |row| row["url"] == "/" }
  abort 'Build with an empty base path first: bundle exec jekyll build --baseurl ""'
end

# Convert links to explicit files relative to each HTML page. Keep query strings
# and anchors intact so that filters and contribution links keep their context.
def offline_url(url, directory)
  path, suffix = url.match(/\A([^?#]*)(.*)\z/m).captures
  return url if path.empty? || path.match?(%r{\A(?://|[a-z][\w+.\-]*:)}i)

  virtual = (Pathname.new("/") + directory + URI::DEFAULT_PARSER.unescape(path)).cleanpath
  target = SOURCE + virtual.relative_path_from(Pathname.new("/"))
  target += "index.html" if target.directory?
  abort "Missing local target #{url.inspect} from #{directory}" unless target.file?
  relative = target.relative_path_from(SOURCE + directory).to_s
  URI::DEFAULT_PARSER.escape(relative, %r{[^a-zA-Z0-9._~/\-]}) + suffix
end

def inline_index(directory)
  rows = INDEX.map { |row| row.merge("url" => offline_url(row.fetch("url"), directory)) }
  # A literal closing script tag inside a title must remain inert.
  data = JSON.generate(rows).gsub(/[<>&\u2028\u2029]/) { |c| format("\\u%04x", c.ord) }
  "<script>window.FCAT_PREVIEW = #{data};</script>\n  "
end

# Match the site's generated start tags, leaving comments and prose alone.
TAG = /<!--.*?-->|<[a-z][\w:-]*\b(?:"[^"]*"|'[^']*'|[^<>"'])*>/im
ATTR = /(\s(?:href|src|action|data-index)\s*=\s*)(["'])(.*?)\2/im

def offline_html(html, directory)
  html.gsub(TAG) do |tag|
    next tag if tag.start_with?("<!--")
    # Fonts are already embedded in the stylesheet for file:// browsers.
    next "" if tag.match?(%r{\A<link\s[^>]*\bas=["']font["'][^>]*\bhref=["']/assets/fonts/}i)

    prefix = tag.match?(%r{\A<script\s[^>]*\bsrc=["']/assets/js/site\.js["']}i) ? inline_index(directory) : ""
    prefix + tag.gsub(ATTR) do
      key, quote, url = Regexp.last_match.captures
      key + quote + offline_url(url, directory) + quote
    end
  end
end

def offline_css(css)
  css.gsub(%r{url\(\s*(['"]?)\.\./fonts/([\w.-]+\.woff2)\1\s*\)}i) do
    bytes = (SOURCE + "assets/fonts" + Regexp.last_match(2)).binread
    "url(data:font/woff2;base64,#{[bytes].pack('m0')})"
  end
end

# Stage a complete copy before replacing a previous preview. Never replace an
# unmarked directory, a symlink or the original Jekyll output.
Dir.mktmpdir("fcat-", OUTPUT.dirname.to_s) do |tmp|
  stage = Pathname.new(tmp) + "_preview"
  entries.select(&:file?).each do |file|
    relative = file.relative_path_from(SOURCE)
    dest = stage + relative
    dest.dirname.mkpath
    case file.extname
    when ".html" then dest.write(offline_html(file.read(encoding: "UTF-8"), relative.dirname))
    when ".css"  then dest.write(offline_css(file.read(encoding: "UTF-8")))
    else FileUtils.cp(file, dest)
    end
  end
  (stage + "PREVIEW.txt").write(NOTICE)
  marker = OUTPUT + "PREVIEW.txt"
  if OUTPUT.symlink? || (OUTPUT.exist? && (marker.symlink? || !marker.file? || marker.read != NOTICE))
    abort "Refusing to replace #{OUTPUT}. Move it aside before rebuilding."
  end
  File.rename(OUTPUT, File.join(tmp, "previous")) if OUTPUT.exist?
  File.rename(stage, OUTPUT)
end
puts "Offline preview ready. Open #{OUTPUT}/index.html"
