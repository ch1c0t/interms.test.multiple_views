require "interms"

module MultipleViews
  class Launcher
    def initialize(@program_name : String)
    end

    def run : Nil
      manager = Interms::Manager.new
      manager.add("overview", command: [companion_executable("interms.test.multiple_views.overview")])
      manager.add("activity", command: [companion_executable("interms.test.multiple_views.activity")])
      manager.add("details", command: [companion_executable("interms.test.multiple_views.details")])

      Interms::Frontend.new(manager).run
    end

    private def companion_executable(name : String) : String
      current_executable = Process.find_executable(@program_name) || File.expand_path(@program_name)
      path = File.join(File.dirname(current_executable), name)
      unless File.file?(path) && File.info(path).executable?
        raise "View executable is missing or not executable: #{path}"
      end
      path
    end
  end

  class View
    getter name : Symbol
    getter title : String
    getter key_hint : String

    @refresh_count = 0
    @events = [] of String
    @detail_value = 0
    @show_details = false

    def initialize(@name : Symbol)
      case @name
      when :overview
        @title = "OVERVIEW VIEW"
        @key_hint = "r  refresh the overview counter"
      when :activity
        @title = "ACTIVITY VIEW"
        @key_hint = "a  append an event     c  clear events"
      when :details
        @title = "DETAILS VIEW"
        @key_hint = "+/-  change the detail value     d  toggle extra details"
      else
        raise ArgumentError.new("Unknown view: #{@name}")
      end
    end

    def run : Nil
      terminal_mode = Interms::TerminalMode.new
      terminal_mode.enter

      begin
        render
        while byte = STDIN.read_byte
          key = byte.chr
          break if key == 'q'
          handle_key(key)
          render
        end
      ensure
        STDOUT.print("\e[0m\e[?25h")
        STDOUT.flush
        terminal_mode.restore
      end
    end

    private def handle_key(key : Char) : Nil
      case @name
      when :overview
        @refresh_count += 1 if key == 'r'
      when :activity
        case key
        when 'a'
          @events << "Event #{@events.size + 1}: input received by activity"
        when 'c'
          @events.clear
        end
      when :details
        case key
        when '+'
          @detail_value += 1
        when '-'
          @detail_value = @detail_value > 0 ? @detail_value - 1 : 0
        when 'd'
          @show_details = !@show_details
        end
      end
    end

    private def render : Nil
      rows, columns = Interms::TerminalMode.dimensions
      lines = [] of String
      lines << "INTERMS MULTI-VIEW INTEGRATION SAMPLE"
      lines << "VIEW: #{@title}"
      lines << "Executable: interms.test.multiple_views.#{@name}"
      lines << "Terminal: #{rows} rows x #{columns} columns"
      lines << ""
      lines << "This view is a separate foreground executable managed by Interms."
      lines << "Its process, terminal screen, and state are independent."

      case @name
      when :overview
        lines << ""
        lines << "Refresh count: #{@refresh_count}"
        lines << "The 'r' key is handled only by this executable."
      when :activity
        lines << ""
        lines << "Events recorded: #{@events.size}"
        if @events.empty?
          lines << "(no events yet)"
        else
          @events.last(8).each { |event| lines << event }
        end
      when :details
        lines << ""
        lines << "Detail value: #{@detail_value}"
        lines << "Extra details: #{@show_details ? "visible" : "hidden"}"
        lines << "The '+' and '-' keys change this view's local state."
        lines << "Details remain unchanged while another view is active." if @show_details
      end

      lines << ""
      lines << "View keys: #{@key_hint}"
      lines << "Press q to stop this view."
      lines << ""
      lines << "Parent navigation: Ctrl+Space, then n/p or 1-9; Ctrl+Space, q quits."

      STDOUT.print("\e[0m\e[2J\e[H")
      lines.each { |line| STDOUT.print(line, "\r\n") }
      STDOUT.flush
    end
  end

end
