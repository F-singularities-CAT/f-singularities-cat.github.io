
# frozen_string_literal: true

# Usage: bundle exec ruby scripts/check_site.rb [output-directory] [base-path]
# Check the built files offline. External websites are never contacted.
require "cgi"
require "json"
require "pathname"
require "set"
require "uri"

PAGES = %w[/ /projects/ /people/ /search/ /404.html].freeze
REMOVED_PAGES = %w[/contribute/ /literature/ /problems/].freeze
ROOT = Pathname.new(ARGV.fetch(0, "_site")).expand_path
BASE = ARGV.fetch(1, "").sub(%r{/+\z}, "")
ORIGIN = ENV["SITE_ORIGIN"].to_s.sub(%r{/+\z}, "").then { |s| s.empty? ? "https://local.invalid" : s }
abort "Missing Jekyll output directory #{ROOT}" unless ROOT.directory?
abort "Base path must start with /" unless BASE.empty? || BASE.start_with?("/")

# The templates emit conventional HTML. Read only attributes in actual start
# tags, skipping comments and the text of scripts and styles.
TAG = /<!--.*?-->|<([a-z][\w:-]*)\b((?:"[^"]*"|'[^']*'|[^<>"'])*)>/im
ATTR = /\s(id|href|src|name|action|data-index)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+))/i

errors = []
anchors = {}
links = []
ROOT.glob("**/*.html").sort.each do |file|
  path = "/" + file.relative_path_from(ROOT).to_s
  ids = anchors[path] = Set.new
  html = file.read(encoding: "UTF-8").gsub(%r{(<(script|style)\b[^>]*>).*?</\2\s*>}im, '\1')
  html.scan(TAG) do |tag, attrs|
    next unless tag

    attrs.scan(ATTR) do |key, quoted, single, bare|
      value = CGI.unescapeHTML(quoted || single || bare)
      case key.downcase
      when "id"
        errors << "#{path} has duplicate id #{value.inspect}" unless ids.add?(value)
      when "name"
        ids.add(value) if tag.casecmp?("a")
      else
        links << [path, value.strip]
      end
    end
  end
end

def output_file(path)
  path = path.delete_prefix(BASE)
  path = "/" if path.empty?
  path += "index.html" if path.end_with?("/")
  path += "/index.html" if (ROOT + path.delete_prefix("/")).directory?
  path
end

PAGES.each do |url|
  errors << "Missing page #{url}" unless anchors.key?(output_file(BASE + url))
end
REMOVED_PAGES.each do |url|
  errors << "Removed page is still published at #{url}" if anchors.key?(output_file(BASE + url))
end

# Resolve references relative to the emitting page, including queries and
# percent-encoded fragments. Reject any escape from the Pages project prefix.
check_link = lambda do |from, value, index: false|
  origin = URI.parse(ORIGIN)
  uri = URI.join(ORIGIN + BASE + from, URI::DEFAULT_PARSER.escape(value, /[^\x21-\x7e]/))
  if [uri.scheme, uri.host, uri.port] != [origin.scheme, origin.host, origin.port]
    errors << "#{from} must link to a local page, got #{value.inspect}" if index
    next
  end
  decoded = URI::DEFAULT_PARSER.unescape(uri.path)
  path = Pathname.new(decoded).cleanpath.to_s
  unless path == BASE || path.start_with?(BASE + "/")
    errors << "#{from} links outside #{BASE} via #{value.inspect}"
    next
  end
  target = output_file(path)
  file = ROOT + target.delete_prefix("/")
  unless file.file? && file.realpath.to_s.start_with?(ROOT.realpath.to_s + "/")
    errors << "#{from} has a broken link to #{value.inspect}"
    next
  end
  fragment = URI::DEFAULT_PARSER.unescape(uri.fragment.to_s)
  if anchors.key?(target) && !fragment.empty? && !fragment.casecmp?("top") && !anchors[target].include?(fragment)
    errors << "#{from} links to missing fragment #{value.inspect}"
  end
  errors << "Search result is not an HTML page: #{value.inspect}" if index && !anchors.key?(target)
  target
rescue URI::Error, ArgumentError => e
  errors << "#{from} has invalid URL #{value.inspect} (#{e.message})"
  nil
end

links.each { |from, href| check_link.call(from, href) }
indexed = Set.new
begin
  data = JSON.parse((ROOT + "search-index.json").read(encoding: "UTF-8"))
  abort "search-index.json must be an array" unless data.is_a?(Array)
  data.each_with_index do |row, i|
    unless row.is_a?(Hash) && %w[title url].all? { |key| row[key].is_a?(String) && !row[key].strip.empty? }
      errors << "search-index.json entry #{i + 1} needs a title and URL"
      next
    end
    target = check_link.call("/search-index.json", row["url"], index: true)

    # Selected mathlib declarations have unique anchors on a shared directory page.
    if target && row["external"] && target == "/code/index.html"
      target += "#" + URI.parse(row["url"]).fragment.to_s
    end
    errors << "Duplicate search result for #{target}" if target && !indexed.add?(target)
  end
rescue JSON::ParserError, Errno::ENOENT => e
  abort "Cannot read search-index.json (#{e.message})"
end

# Research Programs and Lean Proofs & Code are temporarily suppressed.
# Require permanent record pages to appear in the search index.
collections = anchors.keys.grep(%r{\A/id/[^/]+/index\.html\z})

(collections - indexed.to_a).each do |page|
  errors << "#{page} is missing from search-index.json"
end

abort errors.uniq.join("\n") unless errors.empty?
puts "Checked #{anchors.size} HTML pages, #{links.size} links and #{indexed.size} search entries."
puts "All #{collections.size} records appear in the search index."
