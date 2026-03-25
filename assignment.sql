----assessment---
--1. Display stock prices where close_price is not equal to open_price.

select
    *
from
    endeavour.stocks_price_history sph
where
    sph.close_price !=sph.open_price


--2. Fetch top 5 highest closing prices excluding stocks from 'Financial' sector.

select
    *
from
    endeavour.stocks_price_history sph
        join endeavour.stock_fundamentals sf on sph.ticker_symbol =sf.ticker_symbol and sf.sector_id !=40
where
    sph.close_price is not null
order by
    sph.close_price desc
    limit 5

--3. Retrieve maximum high_price for each stock in 2025.

select
    sph.ticker_symbol,
    max(sph.high_price ) as HIGH_price_max
from
    endeavour.stocks_price_history sph
where
    extract(year from sph.trading_date)=2025
  and sph.high_price is not null
group by
    sph.ticker_symbol

--4. Retrieve stock prices ordered by close_price, skip first 10, fetch next 5.

select
    *
from
    endeavour.stocks_price_history sph
order by
    sph.close_price
offset 11
    limit 5

-- 5. Fetch tickers that contain letter 'T'.

select
    sf.ticker_symbol
from
    endeavour.stock_fundamentals sf
where
    sf.ticker_symbol like '%T%'

--6. Retrieve companies whose sector ends with 'Services'.

select
    sf.ticker_symbol ,
    sl.sector_name ,
    sl2.ticker_name
from
    endeavour.stock_fundamentals sf
        join endeavour.sector_lookup sl on sf.sector_id =sl.sector_id
        join endeavour.stocks_lookup sl2  on sf.ticker_symbol =sl2.ticker_symbol
where
    sl.sector_name like '%Services'

--7. Retrieve stock prices between '2025-01-01' and '2025-03-31' for ticker_symbol ‘AAPL’.

select
    *
from
    endeavour.stocks_price_history sph
where
    sph.ticker_symbol ='AAPL'
  and sph.trading_date between to_date('2025-01-01','yyyy-MM-dd') and to_date('2025-03-31','yyyy-MM-dd')


---8. Count number of trading days per month in 2025.
select
    extract ( month from sph.trading_date ) as month,
                sph.ticker_symbol,
                count(*) as no_of_days
from
    endeavour.stocks_price_history sph
where
    extract (year from sph.trading_date )=2025
group by
    extract ( month from sph.trading_date ),
    sph.ticker_symbol


select
    extract ( month from sph.trading_date ) as month,
                count(distinct(sph.trading_date)) as no_of_days
from
    endeavour.stocks_price_history sph
where
    extract (year from sph.trading_date )=2025
group by
    extract ( month from sph.trading_date )


---9. Find ticker with highest total traded volume in 2025.

--          select
--              sph.ticker_symbol
--           from
--              endeavour.stocks_price_history sph
--          where
--          sph.volume =(
--           select
--                max(sph.volume ) as highest_volume
--            from
--               endeavour.stocks_price_history sph
--            where
--               extract(year from sph.trading_date) =2025 )
--           and extract(year from sph.trading_date )=2025
select
    sph.ticker_symbol ,
    max(sph.volume) as High_vol
from
    endeavour.stocks_price_history sph
where
    extract(year from sph.trading_date )=2025
group by
    sph.ticker_symbol
order by
    high_vol desc
    limit 1



---10. Count number of companies per state.



select
    cl.state ,
    count(*) as no_of_companies
from
    endeavour.company_locations cl
group by
    cl.state

--11. Find ticker_symbols that never traded in 2025.

select
    sph.ticker_symbol,
    sph.volume ,
    sph.trading_date
from
    endeavour.stocks_price_history sph
where
    extract(year from sph.trading_date )=2025
  and sph.volume =0




