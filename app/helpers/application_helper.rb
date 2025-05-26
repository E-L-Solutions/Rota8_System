module ApplicationHelper
  def nav_link_class(path)
    base_class = 'flex items-center gap-2 py-2 px-3 rounded transition'
    active_class = 'bg-emerald-700 text-white'
    inactive_class = 'bg-emerald-700 text-gray-200'

    current_page?(path) ? "#{base_class} #{active_class}" : "#{base_class} #{inactive_class}"
  end
end
