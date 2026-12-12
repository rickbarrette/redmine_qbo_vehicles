#The MIT License (MIT)
#
#Copyright (c) 2016 - 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

module Vehicles
  module Patches

    # Adds the vehicle's year, make and model as issue filters and columns, for custom
    # queries like "open issues on 2007-2018 Jeep Wranglers". Each filter is a subquery
    # on vehicles; vehicles is only joined when sorting or grouping by one of the columns.
    module IssueQueryPatch
      # Negative operators match issues without a vehicle too: they become
      # "not one of the issues the positive operator matches".
      NEGATED = { '!' => '=', '!~' => '~', '!*' => '*', '!^' => '^', '!$' => '$' }.freeze

      # A vehicle attribute column; groups by the vehicles column, not the column's name
      class VehicleColumn < QueryAssociationColumn
        def group_by_statement
          sortable
        end

        # The issue's group (QueryColumn's default sends the column name, "vehicle.make", to the issue)
        def group_value(object)
          value_object(object)
        end
      end

      VEHICLE_COLUMNS = { year: :field_vehicle_year, make: :field_vehicle_make, model: :field_vehicle_model }.freeze

      def available_columns
        return @available_columns if @available_columns

        columns = super
        if User.current.allowed_to?(:view_vehicles, nil, global: true)
          VEHICLE_COLUMNS.each do |attribute, caption|
            statement = "#{Vehicle.table_name}.#{attribute}"
            columns << VehicleColumn.new(:vehicle, attribute, caption: caption,
                                         sortable: statement, groupable: statement)
          end
        end
        columns
      end

      # Load the issues' vehicles in one query when a vehicle column is shown
      def base_scope
        scope = super
        scope = scope.preload(:vehicle) if columns.any? { |c| c.name.to_s.start_with?('vehicle.') }
        scope
      end

      def joins_for_order_statement(order_options)
        joins = super
        return joins unless order_options.to_s.include?("#{Vehicle.table_name}.")

        vehicles = "LEFT OUTER JOIN #{Vehicle.table_name} ON #{Vehicle.table_name}.id = #{Issue.table_name}.vehicle_id"
        [joins, vehicles].compact.join(' ')
      end

      def initialize_available_filters
        super
        return unless User.current.allowed_to?(:view_vehicles, nil, global: true)

        add_available_filter 'vehicle_year', type: :integer, name: l(:field_vehicle_year)
        add_available_filter 'vehicle_make', type: :list_optional, name: l(:field_vehicle_make),
                             values: -> { Vehicle.where.not(make: [nil, '']).distinct.order(:make).pluck(:make) }
        add_available_filter 'vehicle_model', type: :string, name: l(:field_vehicle_model)
      end

      def sql_for_vehicle_year_field(field, operator, value)
        sql_for_vehicle_attribute('year', field, operator, value)
      end

      def sql_for_vehicle_make_field(field, operator, value)
        sql_for_vehicle_attribute('make', field, operator, value)
      end

      def sql_for_vehicle_model_field(field, operator, value)
        sql_for_vehicle_attribute('model', field, operator, value)
      end

      private

      def sql_for_vehicle_attribute(column, field, operator, value)
        positive = NEGATED.fetch(operator, operator)
        condition = sql_for_field(field, positive, value, Vehicle.table_name, column)
        vehicles = "SELECT #{Vehicle.table_name}.id FROM #{Vehicle.table_name} WHERE #{condition}"

        if NEGATED.key?(operator)
          "(#{Issue.table_name}.vehicle_id IS NULL OR #{Issue.table_name}.vehicle_id NOT IN (#{vehicles}))"
        else
          "#{Issue.table_name}.vehicle_id IN (#{vehicles})"
        end
      end

    end
  end
end
