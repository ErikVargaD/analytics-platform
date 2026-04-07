# ---------------------------------------------------------------- #
# Looker view definition for dim_employees
# ---------------------------------------------------------------- #

view: employees {
  sql_table_name: {{ _user_attributes['snowflake_analytics_db'] }}.PUBLIC.DIM_EMPLOYEES ;;
  
  # ---------------------------------------------------------------- #
  #                            DIMENSIONS                            #
  # ---------------------------------------------------------------- #
  
  dimension: employee_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.EMPLOYEE_ID ;;
  }
  
  dimension: full_name {
    type: string
    sql: ${TABLE}.FULL_NAME ;;
    link: {
      label: "Employee Dashboard"
      url: "/dashboards/employee_detail?employee_id={{ value }}"
    }
  }
  
  dimension: first_name {
    type: string
    sql: ${TABLE}.FIRST_NAME ;;
  }
  
  dimension: last_name {
    type: string
    sql: ${TABLE}.LAST_NAME ;;
  }
  
  dimension: title {
    type: string
    sql: ${TABLE}.TITLE ;;
  }
  
  dimension_group: hire {
    type: time
    timeframes: [date, month, year]
    sql: ${TABLE}.HIRE_DATE ;;
  }
  
  dimension: years_of_service {
    type: number
    sql: ${TABLE}.YEARS_OF_SERVICE ;;
  }
  
  dimension: salary {
    type: number
    sql: ${TABLE}.SALARY ;;
    value_format_name: usd_0
  }
  
  dimension: manager_id {
    type: number
    sql: ${TABLE}.MANAGER_ID ;;
    hidden: yes
  }
  
  dimension: manager_name {
    type: string
    sql: ${TABLE}.MANAGER_NAME ;;
  }
  
  dimension: manager_title {
    type: string
    sql: ${TABLE}.MANAGER_TITLE ;;
  }
  
  dimension_group: birth {
    type: time
    timeframes: [date, year]
    sql: ${TABLE}.BIRTH_DATE ;;
  }
  
  dimension: age {
    type: number
    sql: ${TABLE}.AGE ;;
  }
  
  dimension: city {
    type: string
    sql: ${TABLE}.CITY ;;
  }
  
  dimension: region {
    type: string
    sql: ${TABLE}.REGION ;;
  }
  
  dimension: country {
    type: string
    sql: ${TABLE}.COUNTRY ;;
    map_layer_name: countries
  }
  
  dimension: phone {
    type: string
    sql: ${TABLE}.PHONE ;;
  }
  
  dimension: employee_level {
    type: string
    sql: ${TABLE}.EMPLOYEE_LEVEL ;;
  }
  
  dimension: tenure_band {
    type: string
    sql: ${TABLE}.TENURE_BAND ;;
  }
  
  # Salary tiers for analysis
  dimension: salary_tier {
    type: tier
    tiers: [40000, 50000, 60000, 70000, 80000]
    style: integer
    sql: ${salary} ;;
  }
  
  # ---------------------------------------------------------------- #
  #                             MEASURES                             #
  # ---------------------------------------------------------------- #
  
  measure: count {
    type: count
    drill_fields: [employee_id, full_name, title, salary]
  }
  
  measure: avg_salary {
    type: average
    sql: ${salary} ;;
    value_format_name: usd_0
  }
  
  measure: total_salary_cost {
    type: sum
    sql: ${salary} ;;
    value_format_name: usd_0
  }
  
  measure: avg_tenure {
    type: average
    sql: ${years_of_service} ;;
    value_format_name: decimal_1
  }
  
  measure: manager_count {
    type: count
    filters: [employee_level: "Manager,Executive"]
  }
}
