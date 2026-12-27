module Csquery
  class Structured
    # Operator name => keyword arguments treated as expression options
    # rather than field values.
    OPERATORS = {
      'and' => [:boost],
      'not' => [:field, :boost],
      'or' => [:boost],
      'term' => [:field, :boost],
      'near' => [:field, :distance, :boost],
      'phrase' => [:field, :boost],
      'prefix' => [:field, :boost],
      'range' => [:field, :boost],
    }.freeze

    # Opening/closing bracket pairs that mark a value as already
    # formatted: a parenthesized expression or a range.
    BRACKET_PAIRS = [
      ['(', ')'],
      ['{', ']'],
      ['{', '}'],
      ['[', '}'],
      ['[', ']'],
    ].freeze

    class << self
      def field(value, name = nil)
        FieldValue.new(value: value, name: name)
      end

      OPERATORS.each do |operator, option_keys|
        define_method("#{operator}_") do |*args, **kwargs|
          options, fields = kwargs.partition { |key, _| option_keys.include?(key) }
                                   .map(&:to_h)
          # Keep the historical option order (field, distance, boost)
          # regardless of the order they were passed in.
          options = option_keys.filter_map { |key| [key, options[key]] if options.key?(key) }.to_h
          Expression.new(operator, *args, options: options, **fields)
        end
      end

      def format_value(value)
        return format_range_values(*value) if value.is_a?(Array)

        return "#{value}" if value.is_a?(Numeric)

        return value.query if value.is_a?(Expression)

        value = value.to_s

        return value if BRACKET_PAIRS.any? do |open, close|
          value.start_with?(open) && value.end_with?(close)
        end

        "'#{escape(value)}'"
      end

      def format_options(options = {})
        return '' unless options

        ' ' + options.map { |k, v| "#{k}=#{v}" }.join(' ')
      end

      private

      def escape(string)
        string.gsub(/\\|\'/) { |word| "\\#{word}" }
      end

      def format_range_values(start_val, end_val = nil)
        start_open = open_ended?(start_val)
        end_open = open_ended?(end_val)

        start_paren = start_open ? '{' : '['
        start_value = start_open ? '' : format_value(start_val)
        end_value = end_open ? '' : format_value(end_val)
        end_paren = end_open ? '}' : ']'

        "#{start_paren}#{start_value},#{end_value}#{end_paren}"
      end

      def open_ended?(value)
        value.nil? || value == ''
      end
    end
  end
end
