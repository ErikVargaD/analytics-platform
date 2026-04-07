# ---------------------------------------------------------------- #
# Looker view definition for fct_order_items
# ---------------------------------------------------------------- #

view: order_items {
  sql_table_name: {{ _user_attributes['snowflake_analytics_db'] }}.PUBLIC.FCT_ORDER_ITEMS ;;
  
  # ---------------------------------------------------------------- #
  #                            DIMENSIONS                            #
  # ---------------------------------------------------------------- #
  
  dimension: line_item_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.LINE_ITEM_KEY ;;
    hidden: yes
  }
  
  dimension: order_id {
    type: number
    sql: ${TABLE}.ORDER_ID ;;
  }
  
  dimension: product_id {
    type: number
    sql: ${TABLE}.PRODUCT_ID ;;
  }
  
  dimension: customer_id {
    type: string
    sql: ${TABLE}.CUSTOMER_ID ;;
    hidden: yes  # Use dimension from customers view
  }
  
  dimension: employee_id {
    type: number
    sql: ${TABLE}.EMPLOYEE_ID ;;
    hidden: yes  # Use dimension from employees view
  }
  
  # Denormalized dimensions (for performance)
  dimension: customer_name {
    type: string
    sql: ${TABLE}.CUSTOMER_NAME ;;
  }
  
  dimension: product_name {
    type: string
    sql: ${TABLE}.PRODUCT_NAME ;;
  }
  
  dimension: category_name {
    type: string
    sql: ${TABLE}.CATEGORY_NAME ;;
  }
  
  dimension: employee_name {
    type: string
    sql: ${TABLE}.EMPLOYEE_NAME ;;
  }
  
  # Dates
  dimension_group: order {
    type: time
    timeframes: [date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.ORDER_DATE ;;
  }
  
  dimension_group: shipped {
    type: time
    timeframes: [date, week, month]
    sql: ${TABLE}.SHIPPED_DATE ;;
  }
  
  # Metrics
  dimension: quantity {
    type: number
    sql: ${TABLE}.QUANTITY ;;
  }
  
  dimension: unit_price {
    type: number
    sql: ${TABLE}.UNIT_PRICE ;;
    value_format_name: usd
  }
  
  dimension: revenue {
    type: number
    sql: ${TABLE}.REVENUE ;;
    value_format_name: usd
  }
  
  dimension: days_to_ship {
    type: number
    sql: ${TABLE}.DAYS_TO_SHIP ;;
  }
  
  dimension: was_discounted {
    type: yesno
    sql: ${TABLE}.WAS_DISCOUNTED = 1 ;;
  }
  
  dimension: on_time_delivery {
    type: yesno
    sql: ${TABLE}.ON_TIME_DELIVERY_FLAG = 1 ;;
  }
  
  # ---------------------------------------------------------------- #
  #                             MEASURES                             #
  # ---------------------------------------------------------------- #
  
  measure: count {
    type: count
    label: "Number of Line Items"
  }
  
  measure: total_revenue {
    type: sum
    sql: ${revenue} ;;
    value_format_name: usd_0
    drill_fields: [order_date, customer_name, product_name, revenue]
  }
  
  measure: avg_revenue_per_line {
    type: average
    sql: ${revenue} ;;
    value_format_name: usd
  }
  
  measure: total_quantity {
    type: sum
    sql: ${quantity} ;;
  }
  
  measure: avg_unit_price {
    type: average
    sql: ${unit_price} ;;
    value_format_name: usd
  }
  
  measure: order_count {
    type: count_distinct
    sql: ${order_id} ;;
  }
  
  measure: avg_order_value {
    type: number
    sql: ${total_revenue} / NULLIF(${order_count}, 0) ;;
    value_format_name: usd
  }
  
  measure: on_time_delivery_rate {
    type: average
    sql: ${TABLE}.ON_TIME_DELIVERY_FLAG ;;
    value_format_name: percent_1
  }
  
  measure: discount_rate {
    type: average
    sql: CASE WHEN ${TABLE}.WAS_DISCOUNTED = 1 THEN 1 ELSE 0 END ;;
    value_format_name: percent_1
  }
  
  measure: avg_days_to_ship {
    type: average
    sql: ${days_to_ship} ;;
    value_format_name: decimal_1
  }
}
