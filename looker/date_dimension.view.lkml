# ---------------------------------------------------------------- #
# Looker view definition for dim_date
# ---------------------------------------------------------------- #

view: date_dimension {
  sql_table_name: {{ _user_attributes['snowflake_analytics_db'] }}.PUBLIC.DIM_DATE ;;
  
  # ---------------------------------------------------------------- #
  #                            DIMENSIONS                            #
  # ---------------------------------------------------------------- #
  
  dimension: date_key {
    type: number
    primary_key: yes
    sql: ${TABLE}.DATE_KEY ;;
    hidden: yes
  }
  
  dimension_group: full {
    type: time
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.FULL_DATE ;;
  }
  
  dimension: year {
    type: number
    sql: ${TABLE}.YEAR ;;
  }
  
  dimension: quarter {
    type: number
    sql: ${TABLE}.QUARTER ;;
  }
  
  dimension: month {
    type: number
    sql: ${TABLE}.MONTH ;;
  }
  
  dimension: week_of_year {
    type: number
    sql: ${TABLE}.WEEK_OF_YEAR ;;
  }
  
  dimension: day_of_week {
    type: number
    sql: ${TABLE}.DAY_OF_WEEK ;;
  }
  
  dimension: day_of_month {
    type: number
    sql: ${TABLE}.DAY_OF_MONTH ;;
  }
  
  dimension: day_of_year {
    type: number
    sql: ${TABLE}.DAY_OF_YEAR ;;
  }
  
  dimension: year_month {
    type: string
    sql: ${TABLE}.YEAR_MONTH ;;
  }
  
  dimension: year_quarter {
    type: string
    sql: ${TABLE}.YEAR_QUARTER ;;
  }
  
  dimension: month_name_short {
    type: string
    sql: ${TABLE}.MONTH_NAME_SHORT ;;
  }
  
  dimension: month_name_long {
    type: string
    sql: ${TABLE}.MONTH_NAME_LONG ;;
  }
  
  dimension: day_name_short {
    type: string
    sql: ${TABLE}.DAY_NAME_SHORT ;;
  }
  
  dimension: day_name_long {
    type: string
    sql: ${TABLE}.DAY_NAME_LONG ;;
  }
  
  dimension: fiscal_year {
    type: number
    sql: ${TABLE}.FISCAL_YEAR ;;
  }
  
  dimension: fiscal_quarter {
    type: number
    sql: ${TABLE}.FISCAL_QUARTER ;;
  }
  
  dimension: is_weekend {
    type: yesno
    sql: ${TABLE}.IS_WEEKEND = 1 ;;
  }
  
  dimension: is_month_start {
    type: yesno
    sql: ${TABLE}.IS_MONTH_START = 1 ;;
  }
  
  dimension: is_month_end {
    type: yesno
    sql: ${TABLE}.IS_MONTH_END = 1 ;;
  }
  
  dimension: is_today {
    type: yesno
    sql: ${TABLE}.IS_TODAY = 1 ;;
  }
  
  dimension: is_yesterday {
    type: yesno
    sql: ${TABLE}.IS_YESTERDAY = 1 ;;
  }
  
  dimension: is_current_week {
    type: yesno
    sql: ${TABLE}.IS_CURRENT_WEEK = 1 ;;
  }
  
  dimension: is_current_month {
    type: yesno
    sql: ${TABLE}.IS_CURRENT_MONTH = 1 ;;
  }
  
  # ---------------------------------------------------------------- #
  #                             MEASURES                             #
  # ---------------------------------------------------------------- #
  
  measure: count {
    type: count
    drill_fields: [full_date, day_name_long, is_weekend]
  }
}
