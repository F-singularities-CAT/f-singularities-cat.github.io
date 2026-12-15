# frozen_string_literal: true

# Usage: bundle exec ruby scripts/validate.rb
# Local checks only. Editorial approval and mathematical review are separate.
require "date"
require "set"
require "uri"
require "yaml"

Dir.chdir(File.expand_path("..", __dir__))

SLUG = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/
SECTIONS = { "OP" => "problems", "LT" => "literature", "PE" => "people",
             "LC" => "code", "PJ" => "wiki" }.freeze

def check(condition, message)
  raise ArgumentError, message unless condition
end

def text?(value)
  value.is_a?(String) && !value.strip.empty?
end

def require_text(row, *keys)
  check(row.is_a?(Hash), "Expected a YAML mapping")
  keys.each { |key| check(text?(row[key]), "#{key} must be nonempty text") }
end

def read_yaml(path, front_matter: false)
  raw = File.read(path, encoding: "UTF-8")
  if front_matter
    check(!raw.match?(/\[\s*replace\b/i), "Replace all bracketed template instructions before publishing")
    raw = raw[/\A---[ \t]*\r?\n(.*?)^---[ \t]*\r?$/m, 1]
    check(raw, "Expected YAML front matter between --- lines")
  end
  YAML.safe_load(raw, permitted_classes: [Date, Time], filename: path)
end

def check_date(value, field)
  check(value.is_a?(String) && value.match?(/\A\d{4}-\d\d-\d\d\z/), "#{field} must be a quoted YYYY-MM-DD")
  Date.iso8601(value)
rescue Date::Error
  raise ArgumentError, "#{field} is not a valid calendar date"
end

def check_metadata(row, topics)
  require_text(row, "title", "description")
  check((row.keys & %w[slug permalink]).empty?, "The filename determines the slug and permalink")
  check(row["topics"].is_a?(Array), "topics must be an array")
  unknown = row["topics"] - topics
  check(unknown.empty?, "Unknown topics #{unknown.inspect}")
  %w[keywords authors].each do |name|
    values = row.fetch(name, [])
    check(values.is_a?(Array) && values.all? { |v| text?(v) }, "#{name} must be an array of strings")
  end
end

def check_https(value, field)
  url = URI.parse(value)
  check(url.is_a?(URI::HTTPS) && text?(url.host) && !url.userinfo,
        "#{field} must be a public HTTPS URL without credentials")
end

def check_references(row)
  %w[citation bibtex doi arxiv].each { |key| require_text(row, key) if row.key?(key) }
  if row["doi"]
    check(row["doi"].match?(%r{\A10\.\d{4,9}/[^\s<>"?#]+\z}), "Use a DOI beginning with 10. without a URL prefix")
  end
  if row["arxiv"]
    pattern = %r{\A(?:\d{4}\.\d{4,5}|[a-zA-Z][a-zA-Z.-]*/\d{7})(?:v[1-9]\d*)?\z}
    check(row["arxiv"].match?(pattern), "Use a quoted arXiv identifier without a URL prefix")
  end
  links = row.fetch("links", [])
  check(links.is_a?(Array), "links must be an array")
  links.each do |link|
    require_text(link, "label", "url")
    check_https(link["url"], "link")
  end
  if row["section"] == "literature"
    check(row["doi"] || row["arxiv"] || !links.empty?, "Literature needs a DOI, arXiv ID or HTTPS link")
  end
end

# Validate the record without downloading, executing, or certifying its code.
# A companion PDF has an independent history, checked by check_versions.
def check_code(row)
  require_text(row, "project_url")
  check_https(row["project_url"], "project_url")
  declarations = row.fetch("declarations", [])
  check(declarations.is_a?(Array) && declarations.all? { |name| text?(name) },
        "declarations must be an array of nonempty strings")
  check(row["status"] != "Lean proof" || !declarations.empty?,
        "A Lean proof needs at least one declaration name")

  releases = row["releases"]
  check(releases.is_a?(Array) && !releases.empty?, "Include at least one code release in releases")
  revisions = Set.new
  previous = nil
  releases.each do |entry|
    require_text(entry, "revision", "url", "toolchain", "check")
    %w[dependencies changes].each { |key| require_text(entry, key) if entry.key?(key) }
    check_https(entry["url"], "release URL")
    revision = entry["revision"].strip
    check(revisions.add?(revision), "Duplicate code revision #{revision}")
    released = check_date(entry["released"], "released")
    check(!previous || released <= previous, "List code releases newest first by release date")
    previous = released
  end
end

def check_versions(row)
  versions = row.fetch("versions", [])
  check(versions.is_a?(Array), "versions must be an array")
  paths = Set.new
  previous = nil
  versions.each do |entry|
    require_text(entry, "version", "pdf", "changes")
    check(entry["version"].match?(/\A\d+(?:\.\d+)+\z/), 'Use quoted dotted versions such as "1.0"')
    version = Gem::Version.new(entry["version"])
    released = check_date(entry["released"], "released")
    if previous
      check(version < previous.first && released <= previous.last, "List distinct versions newest first by version and release date")
    end
    previous = [version, released]
    %w[pdf source].each do |kind|
      next if kind == "source" && !entry.key?(kind)
      path = entry[kind]
      extensions = kind == "pdf" ? %w[.pdf] : %w[.tex .zip]
      valid = %r{\A/(documents|templates/latex)/(?:[\w-][\w.-]*/)*[\w-][\w.-]*\z}
      check(text?(path) && valid.match?(path) && extensions.include?(File.extname(path)),
            "Use /documents/ or /templates/latex/ and #{extensions.join(' or ')} for #{kind}")
      local = path.delete_prefix("/")
      check(File.file?(local) && File.realpath(local) == File.expand_path(local), "Missing or indirect file #{path}")
      check(paths.add?(path), "Each release needs its own file, repeated #{path}")
    end
  end
end

begin
  config = read_yaml("_config.yml")
  check(config.is_a?(Hash), "_config.yml must contain a mapping")
  email = config["editorial_email"]
  repo = config["repository_url"]
  unless [nil, ""].include?(email)
    check(text?(email) && URI::MailTo::EMAIL_REGEXP.match?(email) && email.split("@").last.include?("."),
          "_config.yml needs a valid editorial_email")
  end
  unless [nil, ""].include?(repo)
    check(text?(repo) && repo.match?(%r{\Ahttps://github\.com/[\w-]+/[\w.-]+\z}) && !repo.end_with?(".git", "."),
          "_config.yml needs an HTTPS GitHub repository_url without a trailing slash or .git")
  end
  data = Dir["_data/**/*.{yml,yaml}"].to_h { |path| [path, read_yaml(path)] }
  series = data["_data/series.yml"]
  check(series.is_a?(Hash), "_data/series.yml must map series codes to names")
  rows = data["_data/statuses.yml"]
  check(rows.is_a?(Array), "_data/statuses.yml must contain a list")
  statuses = rows.map do |item|
    require_text(item, "label", "note")
    item["label"]
  end
rescue Psych::Exception, ArgumentError, SystemCallError => e
  abort "Invalid site configuration or data (#{e.message})"
end

programs = Dir["_programs/**/*"].select { |path| File.file?(path) }
records = Dir["_records/**/*"].select { |path| File.file?(path) }
topics = programs.map { |path| File.basename(path, ".md") }
orders = Set.new
errors = []

begin
  examples = data.fetch("_data/mathlib.yml", []) || []
  check(examples.is_a?(Array), "Expected a list of mathlib examples")
  keys = Set.new
  examples.each do |item|
    require_text(item, "key", "title", "declaration", "docs", "source")
    key = item["key"]
    check(SLUG.match?(key) && key.start_with?("mathlib-") && keys.add?(key),
          "Use a unique mathlib- key for #{item['title']}")
    check(item["topics"].is_a?(Array) && (item["topics"] - topics).empty?,
          "Use known topic slugs for #{key}")
    %w[docs source].each { |field| check_https(item[field], "#{key} #{field}") }
    check(item["source"].match?(%r{\Ahttps://github\.com/leanprover-community/mathlib4/blob/[0-9a-f]{40}/.+\.lean#L\d+(?:-L\d+)?\z}),
          "Pin #{key} to a mathlib commit and source line")
    check(URI::DEFAULT_PARSER.unescape(URI.parse(item["docs"]).fragment.to_s) == item["declaration"],
          "The documentation fragment for #{key} must match its declaration")
  end
rescue ArgumentError, URI::Error => e
  errors << "_data/mathlib.yml — #{e.message}"
end

(programs + records).each do |path|
  row = read_yaml(path, front_matter: true)
  check_metadata(row, topics)
  if path.start_with?("_programs/")
    slug = path.delete_prefix("_programs/").delete_suffix(".md")
    check(SLUG.match?(slug) && path.end_with?(".md"), "Use a lowercase hyphenated program filename ending in .md")
    order = row["order"]
    check(order.is_a?(Integer) && order.positive? && orders.add?(order), "order must be a unique positive integer")
    art = row["art"]
    check(text?(art) && SLUG.match?(art) && File.file?("assets/art/#{art}.svg"), "art must name an existing SVG")
  else
    code = path[%r{\A_records/FSCA-([A-Z]{2})-\d{3,}\.md\z}, 1]
    check(code && series.key?(code) && SECTIONS.key?(code), "Use FSCA-XX-001.md with a series in _data/series.yml")
    section = SECTIONS.fetch(code)
    check(row["section"] == section, "#{code} records belong in section #{section}")
    check(statuses.include?(row["status"]), "Choose a status from _data/statuses.yml")
    allowed = case section
              when "people" then ["Directory entry"]
              else read_yaml("#{section}.md", front_matter: true).fetch("classes")
              end
    check(allowed.include?(row["status"]), "Choose a status listed for #{section}")
    if row.key?("index_pdf")
      check([true, false].include?(row["index_pdf"]), "index_pdf must be a boolean")
      check(!row["index_pdf"] || (row["versions"].is_a?(Array) && row["versions"].any?), "PDF indexing requires a version")
    end
    check_references(row)
    check_code(row) if code == "LC"
    if code == "PJ"
      require_text(row, "needs")
      check_date(row["updated"], "updated")
      check(!row["topics"].empty? && !Array(row["authors"]).empty?, "Choose a topic and coordinator")
      members = row.fetch("members", [])
      check(members.is_a?(Array) && members.all? { |m| text?(m) }, "Use a list of participant names")
      if row.key?("contact")
        require_text(row, "contact")
        check(URI::MailTo::EMAIL_REGEXP.match?(row["contact"]) && !row["contact"].match?(/[?&#%]/), "Use a public email address")
      end
      if row.key?("join_url")
        require_text(row, "join_url")
        check_https(row["join_url"], "join_url")
      end
      check(row["status"] != "Open to collaborators" || row["contact"] || row["join_url"], "An open project requires contact or join_url")
    end
    check_versions(row)
  end
rescue Psych::Exception, ArgumentError, URI::Error, SystemCallError => e
  errors << "#{path} — #{e.message}"
end

abort errors.join("\n") unless errors.empty?
puts "Validated #{programs.size} research programs and #{records.size} editorial records."
