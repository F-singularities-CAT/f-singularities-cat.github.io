# frozen_string_literal: true
# The Actions build can use optional Jekyll hooks. Never fetch a remote file
# or build untrusted TeX. Only explicitly opted-in local PDFs are indexed.
require "open3"

Jekyll::Hooks.register :site, :pre_render do |site|
  extracted = 0
  site.collections.fetch("records").docs.each do |doc|
    next unless doc.data["index_pdf"] == true
    path = doc.data.dig("versions", 0, "pdf").to_s
    next unless path.match?(%r{\A/(?:documents|templates/latex)/(?:[\w-][\w.-]*/)*[\w-][\w.-]*\.pdf\z})
    file = site.in_source_dir(path.delete_prefix("/"))
    next unless File.file?(file) && File.realpath(file) == File.expand_path(file)
    begin
      text, _err, status = Open3.capture3("pdftotext", "-enc", "UTF-8", "-nopgbrk", file, "-")
    rescue Errno::ENOENT
      Jekyll.logger.warn "PDF search:", "Install Poppler for full text. Using metadata and page text only."
      break
    end
    unless status.success? && !text.strip.empty?
      Jekyll.logger.warn "PDF search:", "Could not read searchable text from #{path}"
      next
    end
    doc.data["pdf_search"] = text.force_encoding("UTF-8").scrub.gsub(/-\n(?=[a-z])/, "").gsub(/\s+/, " ").strip
    extracted += 1
  end
  Jekyll.logger.info "PDF search:", "Indexed #{extracted} PDFs"
end
