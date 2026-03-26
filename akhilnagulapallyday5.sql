--day 5-----

--get the avg open price and 3rd highest closing price for each stock in the last 180 days


with comp_table1 as(
    select
        sph.ticker_symbol ,
        sph.trading_date ,
        sph.open_price ,
        sph.close_price ,
        avg(sph.open_price) over (partition by sph.ticker_symbol ) as Perticket_avg_op,
        rank() over (partition by sph.ticker_symbol order by sph.close_price desc) as cp_rank
    from
        endeavour.stocks_price_history sph
    where
        sph.trading_date >current_date -233
--               and cp_rank=3
    order by sph.ticker_symbol
)
select
    ct1.ticker_symbol ,
    ct1.cp_rank ,
    ct1.open_price ,
    ct1.close_price ,
    ct1.perticket_avg_op
from
    comp_table1 ct1
where
    ct1.cp_rank=3



    -----for entire table--not just for per stock

    with comp_table1 as(
               select
               sph.ticker_symbol ,
               sph.trading_date ,
               sph.open_price ,
               sph.close_price ,
               avg(sph.open_price) over (partition by sph.ticker_symbol ) as Perticket_avg_op,
               rank() over (order by sph.close_price desc) as cp_rank
            from
               endeavour.stocks_price_history sph
           where
               sph.trading_date >current_date -233
--               and cp_rank=3
--           order by sph.ticker_symbol
             order by cp_rank
            )
select
    ct1.ticker_symbol ,
    ct1.cp_rank ,
    ct1.open_price ,
    ct1.close_price ,
    ct1.perticket_avg_op
from
    comp_table1 ct1
where
    ct1.cp_rank=3



    ---for each year, get the stock with highest close price - using CTE
    with per_year_cprank_table as(
         select
             extract(year from sph.trading_date )as trading_year,
             sph.ticker_symbol ,
             sph.trading_date ,
             sph.close_price ,
             rank() over(partition by extract(year from sph.trading_date) order by sph.close_price desc) as per_year_cp_rank
          from
              endeavour.stocks_price_history sph
          where
             sph.close_price is not null
        )
select
    pyct.trading_year,
    pyct.ticker_symbol ,
    pyct.trading_date ,
    pyct.close_price
from
    per_year_cprank_table pyct
where pyct.per_year_cp_rank=1


      ----find the top 10 stocks by market cap - use window function
    with MarktCp_rank_table as (select
              sf.ticker_symbol ,
              sf.market_cap ,
              sl.ticker_name,
              rank() over(order by sf.market_cap desc ) as mc_rack
           from
               endeavour.stock_fundamentals sf
               join endeavour.stocks_lookup sl on sf.ticker_symbol =sl.ticker_symbol
               )
select
    *
from
    MarktCp_rank_table mcprt
order by
    mcprt.mc_rack
    limit 10

--get the 2nd,4th abd 8th largest stock by market cap for each sector of the economy
with Sector_stock_mkrt_cp_rank_table as(
    select
    sf.ticker_symbol ,
    sf.market_cap ,
    sl.sector_name,
    sl2.ticker_name,
    rank() over(partition by sf.sector_id  order by sf.market_cap desc ) as sector_stock_rank_mrkt_cp
    from
    endeavour.stock_fundamentals sf
    join endeavour.sector_lookup sl on sf.sector_id=sl.sector_id
    join endeavour.stocks_lookup sl2 on sf.ticker_symbol =sl2.ticker_symbol
    )
select
    *
from
    Sector_stock_mkrt_cp_rank_table ssmcrt
where
    ssmcrt.sector_stock_rank_mrkt_cp in (2,4,8)


    --find the top 3 stocks for every state in the US, by market cap

    with state_wise_mktcp_rank_table as (
            select
                 sf.ticker_symbol ,
                 sf.market_cap ,
                 cl.state ,
                 cl.country,
                 rank() over (partition by cl.state order by sf.market_cap desc ) as rank_mktcp,
                 sl.ticker_name
             from
                endeavour.stock_fundamentals sf
                join endeavour.stocks_lookup sl on sf.ticker_symbol=sl.ticker_symbol
                join endeavour.company_locations cl on sf.ticker_symbol  = cl.ticker_symbol
           )
select
    *
from
    state_wise_mktcp_rank_table swmrt
where
    swmrt.rank_mktcp in (1,2,3)
  and UPPER(swmrt.country)='UNITED STATES'




  ---get the stock price history for mar 2015 for the stocks with the 3rd,4th and 5th highest market cap -- using window functions



    with SecondMktCP_table as (
                 select
                    sf.ticker_symbol,
                    sf.market_cap ,
                    rank() over (order by sf.market_cap desc) as Topstocks_rank
                 from
                     endeavour.stock_fundamentals sf
                    order by
                       sf.market_cap desc
                       )
select
    *
from
    endeavour.stocks_price_history sph
        join SecondMktCP_table as smct on smct.ticker_symbol =sph.ticker_symbol
where
    extract(year from sph.trading_date )=2015
  and extract(month from sph.trading_date )=03
  and smct.topstocks_rank in (3,4,5)


  ---get the stock price history for aug 2024 for each top stock  by market cap, for each sector of the economy

    with maxMktcp_table as ( select
                    sf.ticker_symbol ,
                    sf.market_cap ,
                    sf.sector_id ,
--                    max(sf.market_cap ) over (partition by sf.sector_id ) as max_mktcp
                    rank() over(partition by sf.sector_id order by sf.market_cap desc ) as mktcp_rank
                 from
                    endeavour.stock_fundamentals sf
                 order by
                     sf.sector_id
                     )
select
    *
from
    maxMktcp_table mmcpt
        join endeavour.stocks_price_history sph on mmcpt.ticker_symbol =sph.ticker_symbol
        join endeavour.stocks_lookup sl on sl.ticker_symbol =mmcpt.ticker_symbol
        join endeavour.sector_lookup sl2 on sl2.sector_id =mmcpt.sector_id
where
    mmcpt.mktcp_rank=1
--                    mmcpt.max_mktcp =mmcpt.market_cap
  and extract (year from sph.trading_date )=2024
  and extract ( month from sph.trading_date )=08
order by
    mmcpt.ticker_symbol

-- For year 2022, get the stock which had the biggest price drop and when the price drop happened
-- Price Drop - A stock closes lower than it closed previous bussiness day (PREV_CLOSE_PRICE > CLOSE_PRICE)
-- PRICE DROP = (PREV_CLOSE_PRICE - CLOSE_PRICE)

--my way using a computed column---

select
    sph.ticker_symbol ,
    sph.trading_date ,
    sph.open_price ,
    sph.close_price as Current_cp,
    (select sph2.close_price  from endeavour.stocks_price_history sph2 where sph2.trading_date =sph.trading_date-1   limit 1) as prev_close_price
from
    endeavour.stocks_price_history sph
where
    extract(year from sph.trading_date )=2022
order by
    sph.ticker_symbol ,
    sph.trading_date desc

---sir's version--
with prevCP_table as(
    select
    sph.ticker_symbol ,
    sph.trading_date ,
    sph.open_price ,
    sph.close_price as Current_cp,
    lag(sph.close_price ,1)over(partition by sph.ticker_symbol order by sph.trading_date  )as prev_cp
    from
    endeavour.stocks_price_history sph
    where
    extract(year from sph.trading_date )=2022
    order by
    sph.ticker_symbol ,
    sph.trading_date desc
    )
select
    pct.ticker_symbol ,
    pct.trading_date ,
    pct.current_cp ,
    pct.prev_cp ,
    (pct.prev_cp -pct.current_cp ) as price_drop,
    ((pct.prev_cp -pct.current_cp )/pct.prev_cp)*100 as percent_price_drop
from
    prevCP_table pct
where
    prev_cp>current_cp
order by
    percent_price_drop desc
    limit 1

-----Assessment---

with A as (
    select
    sf.subsector_id,
    avg(sf.market_cap) as avg_mcp
    from
    endeavour.stock_fundamentals sf
    group by
    sf.subsector_id ),
    B as(
    select
    A.subsector_id ,
    A.avg_mcp ,
    sl2.sector_id ,
    sl2.sector_name ,
    sl.subsector_name ,
    rank() over(partition by sl2.sector_id   order by A.avg_mcp desc) as rank_avg_mcp
    from
    A join endeavour.subsector_lookup sl on sl.subsector_id =A.subsector_id
    join endeavour.sector_lookup sl2 on sl2.sector_id =sl.sector_id )
select
    B.sector_name,
    B.subsector_name ,
    round(B.avg_mcp,2) as avg_mktcp,
    B.rank_avg_mcp as rank
from
    A  join B on A.subsector_id =B.subsector_id
where
    B.rank_avg_mcp in (1,2,3)
order by
    B.sector_name,
    B.rank_avg_mcp