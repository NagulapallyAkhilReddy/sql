----day 6---
---discussed about union, union all and except ---
--for oracle we have MINUS instead of except---
---gotta do, what sir has did while explaining this concept--
--

--
--in one subquery, --sir's version---
--for assessment--For each sector, find the Top 3 subsectors with the highest average market map
with Rank_table_for_avg_mcp_per_sector_per_subsector as( select
                                                             sl.sector_name  ,
                                                             sl2.subsector_name ,
                                                             avg(sf.market_cap) as avg_mcp,
                                                             rank()over(partition by sl.sector_name order by avg(sf.market_cap ) desc ) as rank_avg_mcp
                                                         from
                                                             endeavour.stock_fundamentals sf
                                                                 join endeavour.sector_lookup sl on sl.sector_id =sf.sector_id
                                                                 join endeavour.subsector_lookup sl2 on sf.subsector_id =sl2.subsector_id
                                                         group by
                                                             sl.sector_name ,
                                                             sl2.subsector_name
                                                         order by
                                                             sl.sector_name )
select
    *
from
    Rank_table_for_avg_mcp_per_sector_per_subsector as rt
where
    rt.rank_avg_mcp <4

    -- DURING THE PEROID OF 2022 TO 2024, IDENTIFY THE TOP PERFORMING STOCK FOR EACH STATE IN EACH YEAR AND ITS PERFORMACE
-- BEST PERFORMING STOCK IS % GROWTH BETWEEN CLOSING PRICE "EOY(end of year)" AND OPENING PRICE "SOY(start of year)"
    --my
    with tab1 as( select
           extract(year from sph.trading_date) as Trading_year,
           min(sph.trading_date)as start_date,
           max(sph.trading_date)as end_date
         from
            endeavour.stocks_price_history sph
        where
            extract(year from sph.trading_date ) in (2022,2023,2024)
        group by
             extract(year from sph.trading_date )
             ), tab2 as(
             select
                  t1.trading_year,
                  sph.trading_date,
                  sph.ticker_symbol,
                  sph.open_price,
                  sph.close_price,
                  lag(sph.close_price,-1)over(partition by t1.trading_year,sph.ticker_symbol order by sph.trading_date) as yearend_cp
              from
                 tab1 t1
                 join endeavour.stocks_price_history sph on sph.trading_date in (t1.start_date,t1.end_date)
             ), tab3 as (
             select
                  t2.*,
                  ((t2.yearend_cp-t2.open_price)/t2.open_price)*100 as performance,
                  cl.state,
                  rank()over(partition by t2.trading_year,cl.state order by ((t2.yearend_cp-t2.open_price)/t2.open_price)*100 desc ) as rank_performance
               from
                  tab2 t2
                  join endeavour.company_locations cl on cl.ticker_symbol=t2.ticker_symbol and cl.country='United States'
               where
                  t2.yearend_cp is not null)
select
    t3.state,
--            sl.state_name,
    t3.trading_year,
    t3.ticker_symbol,
    t3.performance
--            t3.rank_performance
from
    tab3 t3
--           join endeavour.state_lookup sl on sl.state_symbol=t3.state
where
    t3.rank_performance=1
order by
    t3.state,
    t3.trading_year



    -------
    with TABLE_D_1 as (
		select
				extract(year from sph.trading_date ) as Trading_YEAR,
				min(sph.trading_date) as Start_Date,
				max(sph.trading_date) as End_Date
		from
				endeavour.stocks_price_history sph
		where
				extract(year from sph.trading_date ) in (2022, 2023, 2024)
		group by
				extract(year from sph.trading_date )
					),
			TABLE_D_2 as (select
						t1.Trading_YEAR,
						sph.ticker_symbol,
						sph.trading_date,
						sph.open_price,
						sph.close_price,
						lag(sph.close_price ,-1) over (partition by t1.Trading_YEAR,sph.ticker_symbol order by sph.trading_date ) as YEAREND_CP
					from
						TABLE_D_1 t1
						join endeavour.stocks_price_history sph on extract(year from sph.trading_date)= t1.Trading_YEAR
					where
						 sph.trading_date in (t1.Start_Date, t1.End_Date)
					order by
						Trading_YEAR,
						Ticker_symbol,
						trading_date),
							TABLE_D_3 as (select
						 		t2.Trading_YEAR,
						 		cl.state,
						 		cl.country,
						 		t2.ticker_symbol,
						 		t2.open_price,
						 		t2.YEAREND_CP,
						 		((t2.YEAREND_CP - t2.open_price)/t2.open_price)*100 as PERFORMANCE
						 	from
						 		TABLE_D_2 t2
						 		join endeavour.company_locations cl on cl.ticker_symbol = t2.ticker_symbol
						 	where
						 		t2.YEAREND_CP is not null
						 		and cl.country = 'United States'
						 	order by
						 		Trading_YEAR,
						 		state,
						 		PERFORMANCE desc),
						 			TABLE_D_4 as (select
						 			t3.*,
						 			rank()over(partition by t3.Trading_YEAR,t3.state order by t3.PERFORMANCE desc) as YEAR_STATE_RANK
						 			from
						 			TABLE_D_3 t3
						 			order by
						 			Trading_YEAR,
						 			state)
select
    t4.Trading_YEAR,
    (select sl.state_name from endeavour.state_lookup sl where sl.state_symbol=t4.state) as State_name,
    (select sl.ticker_symbol from endeavour.stocks_lookup sl where sl.ticker_symbol =t4.ticker_symbol),
    round(t4.PERFORMANCE::numeric,2) as PERFORMANCE_2
from
    TABLE_D_4 t4
where
    YEAR_STATE_RANK = 1
order by
    State_name,
    trading_year