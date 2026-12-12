#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

require File.expand_path('../test_helper', __dir__)

class IssueQueryVehicleFiltersTest < ActiveSupport::TestCase
  include QboVehiclesTestHelper

  def setup
    User.current = User.find(1)
    @customer = create_customer
    @jeep = create_vehicle(customer: @customer)
    @ford = create_vehicle(customer: @customer, vin: VIN2, year: 2012, make: 'Ford', model: 'F-150')
    Issue.update_all(vehicle_id: nil)
    Issue.where(id: 1).update_all(customer_id: @customer.id, vehicle_id: @jeep.id)
    Issue.where(id: 2).update_all(customer_id: @customer.id, vehicle_id: @ford.id)
  end

  def matching_ids(field, operator, values)
    query = IssueQuery.new(name: '_', project: nil)
    query.filters = {}
    query.add_filter('status_id', '*')
    query.add_filter(field, operator, values)
    query.issues.map(&:id).sort
  end

  def test_the_filters_are_available
    query = IssueQuery.new
    %w(vehicle_year vehicle_make vehicle_model).each { |f| assert query.available_filters.key?(f), f }
    assert_equal %w(Ford Jeep), query.available_filters['vehicle_make'][:values]
  end

  def test_the_filters_need_view_vehicles
    User.current = User.anonymous
    assert_not IssueQuery.new.available_filters.key?('vehicle_year')
  end

  def test_year
    assert_equal [1], matching_ids('vehicle_year', '=', ['2018'])
    assert_equal [1, 2], matching_ids('vehicle_year', '><', ['2010', '2020'])
    assert_equal [1], matching_ids('vehicle_year', '>=', ['2015'])
  end

  def test_make
    assert_equal [2], matching_ids('vehicle_make', '=', ['Ford'])
    assert_equal [1, 2], matching_ids('vehicle_make', '*', [''])
  end

  def test_model_contains
    assert_equal [1], matching_ids('vehicle_model', '~', ['wrang'])
  end

  def test_negative_operators_include_issues_without_a_vehicle
    all = Issue.visible.pluck(:id).sort
    assert_equal all - [2], matching_ids('vehicle_make', '!', ['Ford'])
    assert_equal all - [1, 2], matching_ids('vehicle_make', '!*', [''])
    assert_equal all - [1], matching_ids('vehicle_model', '!~', ['wrangler'])
  end

  def query_with(columns: [], sort: nil, group_by: nil)
    query = IssueQuery.new(name: '_', project: nil, column_names: [:subject] + columns, group_by: group_by)
    query.filters = {}
    query.add_filter('status_id', '*')
    query.add_filter('vehicle_make', '*', [''])
    query.sort_criteria = [sort] if sort
    query
  end

  def test_the_columns_are_available
    names = IssueQuery.new.available_columns.map(&:name)
    assert_includes names, :'vehicle.year'
    assert_includes names, :'vehicle.make'
    assert_includes names, :'vehicle.model'

    User.current = User.anonymous
    assert_not_includes IssueQuery.new.available_columns.map(&:name), :'vehicle.year'
  end

  def test_the_column_values
    query = query_with(columns: [:'vehicle.year', :'vehicle.make', :'vehicle.model'])
    column = query.columns.detect { |c| c.name == :'vehicle.model' }
    values = query.issues.to_h { |issue| [issue.id, column.value_object(issue)] }
    assert_equal({ 1 => 'Wrangler', 2 => 'F-150' }, values)
  end

  def test_sorting_by_year
    assert_equal [2, 1], query_with(sort: ['vehicle.year', 'asc']).issues.map(&:id)
    assert_equal [1, 2], query_with(sort: ['vehicle.year', 'desc']).issues.map(&:id)
  end

  def test_grouping_by_make
    query = query_with(group_by: 'vehicle.make')
    assert_equal({ 'Ford' => 1, 'Jeep' => 1 }, query.result_count_by_group)
    assert_equal 2, query.issues.size
  end
end
