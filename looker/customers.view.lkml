# ---------------------------------------------------------------- #
# Looker view definition for dim_customers
# ---------------------------------------------------------------- #

view: customers {
  sql_table_name: {{ _user_attributes['snowflake_analytics_db'] }}.PUBLIC.DIM_CUSTOMERS ;;
  
  # ---------------------------------------------------------------- #
  #                            DIMENSIONS                            #
  # ---------------------------------------------------------------- #
  
  dimension: customer_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.CUSTOMER_ID ;;
  }
  
  dimension: company_name {
    type: string
    sql: ${TABLE}.COMPANY_NAME ;;
    link: {
      label: "Customer Dashboard"
      url: "/dashboards/customer_detail?customer_id={{ value }}"
    }
  }
  
  dimension: contact_name {
    type: string
    sql: ${TABLE}.CONTACT_NAME ;;
  }
  
  dimension: city {
    type: string
    sql: ${TABLE}.CITY ;;
  }
  
  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}.COUNTRY ;;
  }
  
  dimension: customer_segment {
    type: string
    sql: ${TABLE}.CUSTOMER_SEGMENT ;;
    description: "Value-based segmentation: Prospect, Low, Mid, High, VIP"
  }
  
  dimension: activity_status {
    type: string
    sql: ${TABLE}.ACTIVITY_STATUS ;;
    description: "Never Ordered, Churned, At Risk, Active"
  }
  
  dimension_group: first_order {
    type: time
    timeframes: [date, week, month, year]
    sql: ${TABLE}.FIRST_ORDER_DATE ;;
  }
  
  dimension_group: last_order {
    type: time
    timeframes: [date, week, month, year]
    sql: ${TABLE}.LAST_ORDER_DATE ;;
  }
  
  dimension: days_since_last_order {
    type: number
    sql: ${TABLE}.DAYS_SINCE_LAST_ORDER ;;
  }
  
  # Bins for segmentation
  dimension: days_since_last_order_tier {
    type: tier
    tiers: [30, 60, 90, 180]
    style: integer
    sql: ${days_since_last_order} ;;
  }
  
  # ---------------------------------------------------------------- #
  #                              MESURES                             #
  # ---------------------------------------------------------------- #
  
  measure: count {
    type: count
    drill_fields: [customer_id, company_name, total_orders, lifetime_value]
  }
  
  measure: total_lifetime_value {
    type: sum
    sql: ${TABLE}.LIFETIME_VALUE ;;
    value_format_name: usd
  }
  
  measure: avg_lifetime_value {
    type: average
    sql: ${TABLE}.LIFETIME_VALUE ;;
    value_format_name: usd
  }
  
  measure: avg_order_value {
    type: average
    sql: ${TABLE}.AVG_ORDER_VALUE ;;
    value_format_name: usd
  }
  
  measure: total_orders {
    type: sum
    sql: ${TABLE}.TOTAL_ORDERS ;;
  }
  
  measure: avg_on_time_delivery_pct {
    type: average
    sql: ${TABLE}.ON_TIME_DELIVERY_PCT ;;
    value_format_name: percent_1
  }
}
