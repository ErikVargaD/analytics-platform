# ---------------------------------------------------------------- #
# Main explore joining all ecommerce dimensions and facts
# ---------------------------------------------------------------- #

include: "*.view.lkml"

explore: order_items {
  label: "E-Commerce Sales"
  description: "Analyze orders, revenue, customers, products, and employees"
  
  # Join to customer dimension
  join: customers {
    type: left_outer
    sql_on: ${order_items.customer_id} = ${customers.customer_id} ;;
    relationship: many_to_one
  }
  
  # Join to product dimension  
  join: products {
    type: left_outer
    sql_on: ${order_items.product_id} = ${products.product_id} ;;
    relationship: many_to_one
  }
  
  # Join to employee dimension
  join: employees {
    type: left_outer
    sql_on: ${order_items.employee_id} = ${employees.employee_id} ;;
    relationship: many_to_one
  }
  
  # Join to date dimension
  join: date_dimension {
    type: left_outer
    sql_on: ${order_items.order_date_key} = ${date_dimension.date_key} ;;
    relationship: many_to_one
  }
  
  # Default filters
  sql_always_where: ${order_items.order_date} >= '2023-01-01' ;;
  
  # Suggested fields for quick starts
  fields: [
    ALL_FIELDS*,
    -customers.customer_id,
    -products.product_id,
    -employees.employee_id
  ]
}

# Alternate explore starting from customers
explore: customers {
  label: "Customer Analytics"
  description: "Analyze customer segments, lifetime value, and behavior"
  
  join: order_items {
    type: left_outer
    sql_on: ${customers.customer_id} = ${order_items.customer_id} ;;
    relationship: one_to_many
  }
}
