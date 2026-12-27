module Csquery
  class Expression
    def initialize(operator, *args, options: {}, **kwargs)
      @operator = operator
      @options = options
      @fields = []

      args.each do |arg|
        @fields << (arg.is_a?(FieldValue) ? arg : FieldValue.new(value: arg))
      end

      kwargs.sort_by {|k, _| k }.each do |k, v|
        @fields << FieldValue.new(name: k, value: v)
      end

      raise ArgumentError, "at least one field is required" if @fields.empty?
    end

    def query
      options = Structured.format_options(@options).strip
      parts = [@operator]
      parts << options unless options.empty?
      parts.concat(@fields.map(&:to_s))
      "(#{parts.join(' ')})"
    end

    def to_s
      query
    end
  end
end
