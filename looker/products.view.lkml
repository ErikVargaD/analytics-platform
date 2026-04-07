# ---------------------------------------------------------------- #
# Looker view definition for dim_products
# ---------------------------------------------------------------- #

view: products {
  sql_table_name: {{ _user_attributes['snowflake_analytics_db'] }}.PUBLIC.DIM_PRODUCTS ;;
  
  # ---------------------------------------------------------------- #
  #                            DIMENSIONS                            #
  # ---------------------------------------------------------------- #
  
  dimension: product_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.PRODUCT_ID ;;
  }
  
  dimension: product_name {
    type: string
    sql: ${TABLE}.PRODUCT_NAME ;;
    link: {
      label: "Product Dashboard"
      url: "/dashboards/product_detail?product_id={{ value }}"
    }
  }
  
  dimension: category_id {
    type: number
    sql: ${TABLE}.CATEGORY_ID ;;
    hidden: yes
  }
  
  dimension: category_name {
    type: string
    sql: ${TABLE}.CATEGORY_NAME ;;
  }
  
  dimension: category_description {
    type: string
    sql: ${TABLE}.CATEGORY_DESCRIPTION ;;
  }
  
  dimension: supplier_id {
    type: number
    sql: ${TABLE}.SUPPLIER_ID ;;
    hidden: yes
  }
  
  dimension: supplier_name {
    type: string
    sql: ${TABLE}.SUPPLIER_NAME ;;
  }
  
  dimension: supplier_city {
    type: string
    sql: ${TABLE}.SUPPLIER_CITY ;;
  }
  
  dimension: supplier_country {
    type: string
    sql: ${TABLE}.SUPPLIER_COUNTRY ;;
    map_layer_name: countries
  }
  
  dimension: unit_price {
    type: number
    sql: ${TABLE}.UNIT_PRICE ;;
    value_format_name: usd
  }
  
  dimension: units_in_stock {
    type: number
    sql: ${TABLE}.UNITS_IN_STOCK ;;
  }
  
  dimension: stock_status {
    type: string
    sql: ${TABLE}.STOCK_STATUS ;;
  }
  
  dimension: is_available {
    type: yesno
    sql: ${TABLE}.IS_AVAILABLE = 1 ;;
  }
  
  # Price tiers for analysis
  dimension: price_tier {
    type: tier
    tiers: [10, 25, 50, 100]
    style: integer
    sql: ${unit_price} ;;
  }
  
  # ---------------------------------------------------------------- #
  #                             MEASURES                             #
  # ---------------------------------------------------------------- #
  
  measure: count {
    type: count
    drill_fields: [product_id, product_name, category_name, unit_price]
  }
  
  measure: avg_price {
    type: average
    sql: ${unit_price} ;;
    value_format_name: usd
  }
  
  measure: total_inventory_value {
    type: sum
    sql: ${unit_price} * ${units_in_stock} ;;
    value_format_name: usd_0
  }
  
  measure: total_units_in_stock {
    type: sum
    sql: ${units_in_stock} ;;
  }
  
  measure: out_of_stock_count {
    type: count
    filters: [stock_status: "Out of Stock"]
  }
  
  measure: low_stock_count {
    type: count
    filters: [stock_status: "Low Stock"]
  }
}
