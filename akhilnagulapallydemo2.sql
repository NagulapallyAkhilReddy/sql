--demo 2--


--find the average open price for each stock in the last 18 days

select
    sph.ticker_symbol ,
    avg(sph.open_price ) over (partition by sph.ticker_symbol order by sph.trading_date  ),
    sph.trading_date,
    sph.open_price ,
    sph.close_price
from
    endeavour.stocks_price_history sph
where
    sph.trading_date >=(select
                            max(sph.trading_date)
                        from
                            endeavour.stocks_price_history sph )-18
  and sph.ticker_symbol in('AAPL','MSFT','NVDA')


--Average Price for each month vs daily price of AAPL, AMD, NVDA, TSLA in the month of Feb, March, April 2020
select
    sph.ticker_symbol ,
    sph.trading_date ,
    sph.open_price ,
    extract(month from sph.trading_date) as month_p,
    avg(sph.open_price  ) over(partition by sph.ticker_symbol,extract(month from sph.trading_date),extract(year from sph.trading_date)) as avg_price
from
    endeavour.stocks_price_history sph
where
    extract( month from sph.trading_date )in (02,03,04)
  and extract(year from sph.trading_date )in (2020,2021)
  and sph.ticker_symbol in ('AAPL', 'AMD', 'NVDA', 'TSLA')

  -- Rank the cities in each state by their total market cap
    with Total_mktcp_by_citities as (select
                cl.state ,
                cl.city,
                sum(sf.market_cap )as total_mcp
             from
                endeavour.stock_fundamentals sf
                join endeavour.company_locations cl on sf.ticker_symbol =cl.ticker_symbol
             group by
                cl.state ,
                cl.city
                )
select
    tmbc.state ,
    tmbc.city,
    rank()over(partition by tmbc.state order by tmbc.total_mcp desc ) as rank_tmcp,
    tmbc.total_mcp
from
    Total_mktcp_by_citities tmbc
order by
    tmbc.state ,
    3




---
select
    cl.state ,
    cl.city ,
    count(sf.ticker_symbol ) as no_of_firms,
    sum(sf.market_cap ) as total_mktcp,
    avg(sf.market_cap) as avg_mktcp,
    max(sf.market_cap) as highest_mktcp,
    min(sf.market_cap) as lowest_mktcp,
    rank()over(partition by cl.state order by count(sf.market_cap) desc) as rank_no_of_firms,
    rank() over(partition by cl.state order by sum(sf.market_cap) desc) as rank_totalmktcp,
    rank()over(partition by cl.state order by avg(sf.market_cap) desc) as rank_avgmktcp,
    rank()over(partition by cl.state order by min(sf.market_cap) desc) as rank_minmktcp,
    rank()over(partition by cl.state order by max(sf.market_cap) desc) as rank_maxmktcp
from
    endeavour.stock_fundamentals sf
        join endeavour.company_locations cl on sf.ticker_symbol =cl.ticker_symbol
group by
    cl.state ,
    cl.city

    --query on lag
    --Of all the Blue Chip stock available in our database (100B and above MC), caculate annual return for year 2023 and rank them
--(close_price_End_of_year -  Open_price_begining_of_year)/Open_price_begining_of_year
-- demonstate sum in window fucntions
    with X as (select
          sf.ticker_symbol
       from
          endeavour.stock_fundamentals sf
       where
           sf.market_cap >100000000000), Y as(
           select
                sph.ticker_symbol ,
                min(sph.trading_date ) as start_date,
                max(sph.trading_date ) as end_date
             from
                endeavour.stocks_price_history sph
                join X on x.ticker_symbol =sph.ticker_symbol
             where
                 extract(year from sph.trading_date )=2023
              group by
                 sph.ticker_symbol ), Z as(
                 select
                      Y.ticker_symbol ,
                      Y.start_date ,
                      Y.end_date ,
                      sph.open_price ,
                      sph.close_price ,
                      sph.trading_date,
                      lag(sph.close_price ,-1) over(partition by y.ticker_symbol order by sph.trading_date  ) as year_close_price
                   from
                     Y join endeavour.stocks_price_history sph on y.ticker_symbol =sph.ticker_symbol
                     and sph.trading_date in (Y.start_date ,Y.end_date ))
select
    Z.*,
    ((z.year_close_price -z.open_price )/z.open_price) as annual_return,
    rank() over( order by ((z.year_close_price -z.open_price )/z.open_price))
from
    Z
where
    Z.year_close_price is not null


    ----to get the missing stock--
    ( select
          sf.ticker_symbol
      from
          endeavour.stock_fundamentals sf
      where
          sf.market_cap >100000000000)
      except ( with X as (select
          sf.ticker_symbol
          from
          endeavour.stock_fundamentals sf
          where
          sf.market_cap >100000000000)
      select
          sph.ticker_symbol
      from
          endeavour.stocks_price_history sph
          join X on x.ticker_symbol =sph.ticker_symbol
      where
          extract(year from sph.trading_date )=2023
      group by
          sph.ticker_symbol )

             