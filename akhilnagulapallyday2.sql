------------------DAY2--------------------


---get stocks by market cap ranks from 5 to 9

select
    *
from
    endeavour.stock_fundamentals sf
order by
    sf.market_cap  desc
offset 4
    limit 5



---like clause example - fuzzy string search

select
    *
from
    endeavour.stocks_lookup sl
where
    sl.ticker_name like '%Inc.'


---find total number of stocks traded in our database  -- query 1

select
    count(*) as total_stocks
from
    endeavour.stock_fundamentals sf

---find total number of stocks traded in our database  -- query 2


select
    count(distinct(sph.ticker_symbol)) as total_stocks --remove duplicates using distinct
from
    endeavour.stocks_price_history sph

----find the oldest trading date from our database

select
    *
from
    endeavour.stocks_price_history sph
order by
    sph.trading_date
    limit 1


----best way using aggregate functions
select
    min(sph.trading_date ) as Oldest_trading_date
from
    endeavour.stocks_price_history sph


---How many trading dates are there in our database

select
    count(distinct(sph.trading_date)) as total_dates
from
    endeavour.stocks_price_history sph


--Strategy 1 to deal with dates - using to_date function
--Get  the stock price history for apple on june 21, 2024

select
    *
from
    endeavour.stocks_price_history sph
where
    sph.trading_date = to_date('2024-06-21','yyyy-MM-dd') ---in postgres we can use directly like '2024-06-21'
  and sph.ticker_symbol =UPPER('aapl')

--Get the stock price history for apple from june 21, 2024 to july 3, 2024

select
    *
from
    endeavour.stocks_price_history sph
where
    sph.trading_date between  to_date('2024-06-21','yyyy-MM-dd') and to_date('2024-07-03','yyyy-MM-dd')
  and sph.ticker_symbol= 'AAPL'


--Get the stock price hitory for apple on june 21, july 17, aug 19 and sept 16 of 2024


select
    *
from
    endeavour.stocks_price_history sph
where
    sph.trading_date in (to_date('2024-06-21','yyyy-MM-dd'),to_date('2024-07-17','yyyy-MM-dd'),to_date('2024-08-19','yyyy-MM-dd'),to_date('2024-09-16','yyyy-MM-dd'))
  and sph.ticker_symbol ='AAPL'


--Strategy 2 to deal with dates - using current date (sysdate()  fun in oracle)
--get the stock price history for apple for thr last 250 days


select
            current_date as todays_date, --computed column
            sph.*
from
    endeavour.stocks_price_history sph
where
    sph.ticker_symbol ='AAPL'
  and sph.trading_date > current_date - 250


---get the stock price history for apple from june 21, to july 3 and on aug 13 in 2024


select
    *
from
    endeavour.stocks_price_history sph
where
    ((sph.sph.trading_date between to_date('2024-06-21','yyyy-MM-dd') and to_date('2024-07-03','yyyy-MM-dd'))
        or sph.trading_date = to_date('2024-08-13','yyyy-MM-dd')
         and sph.ticker_symbol ='AAPL'

--strategy 3 deal with dates -- using extract fun
--get stock price history for apple for may 2018

select
    *
from
    endeavour.stocks_price_history sph
where
    extract (year from sph.trading_date)=2018
  and extract (month from sph.trading_date)=5
  --and extract (day from sph.trading_date) =19
  and sph.ticker_symbol='AAPL'

--find the avg open price and sum o fthe vol for apple stcok in feb 2025
select
    avg(sph.open_price) as avg_opn_price,
    sum(sph.volume ) as vol_total
from
    endeavour.stocks_price_history sph
where
    sph.ticker_symbol ='AAPL'
  and extract(year from sph.trading_date )=2025
  and extract (month from sph.trading_date )=2

--get the count of stocks that existed in 1962


select
    count(distinct(sph.ticker_symbol )) as Stocks_count
from
    endeavour.stocks_price_history sph
where
    extract ( year from sph.trading_date)=1962


--for the year 2022, get teh stock which had the biggest price drop happend
-- stocks price history
--price drop - a stock closes lower than it opens (OPEN_PRICE>CLOSE_PRICE), price drop =(open_price - close_price)

select
    sph.ticker_symbol,
    sph.trading_date,
    sph.open_price,
    sph.close_price,
    (sph.open_price - sph.close_price ) as price_drop,
    ROUND((((sph.open_price - sph.close_price)/sph.open_price)*100)::numeric,2) as percent_price_drop
from
    endeavour.stocks_price_history sph
where
    extract( year  from sph.trading_date )=2022
  and sph.open_price > sph.close_price
order by percent_price_drop desc
    limit 1



---calculate the avg market cap for each sector of the econonmy

select
    sf.sector_id , round(avg(sf.market_cap )::numeric,2) as sector_avg_mktcp
from
    endeavour.stock_fundamentals sf
group by
    sf.sector_id
order by sector_avg_mktcp desc

--find the no.of subsectors in each sector of the economy
select
    sl.sector_id,
    count(sl.subsector_id ) as subsector_count
from
    endeavour.subsector_lookup sl
group by
    sl.sector_id
order by
    sl.sector_id

--find the no.of subsectors in each sector of the economy - on stock_fundamentals table
select
    sf.sector_id,
    count(distinct(sf.subsector_id)) as subsector_count
from
    endeavour.stock_fundamentals sf
group by
    sf.sector_id
order by
    subsector_count

--for the year 2022, find the avg close price for each stock
select
    sph.ticker_symbol,
    avg(sph.close_price ) as avg_close_price
from
    endeavour.stocks_price_history sph
where
    extract(year from sph.trading_date )=2022
group by sph.ticker_symbol


---this is the query to verify the above query
select
    count(distinct(sph.ticker_symbol))
from
    endeavour.stocks_price_history sph
where
    extract(year from sph.trading_date )=2022


---calculate the total no.of trading days for each stock---
select
    sph.ticker_symbol,
    count(sph.trading_date ) as days_traded
from
    endeavour.stocks_price_history sph
group by
    sph.ticker_symbol
order by
    days_traded ,
    sph.ticker_symbol


--find the no of stocks traded for each year
select
    extract(year from sph.trading_date) as traded_year,
    count(distinct(sph.ticker_symbol))
from
    endeavour.stocks_price_history sph
--group by traded_year -- breaks in oracle
group by
    extract(year from sph.trading_date) --this should work in all sql databases
order by traded_year



--for each year, find the highest closing price for each ticker for years 2015 - 2024
select
    extract(year from sph.trading_date) as trading_year,
    sph.ticker_symbol,
    max(sph.close_price) as max_cp
from
    endeavour.stocks_price_history sph
where
    extract(year from sph.trading_date ) between 2022 and 2024
group by
    extract(year from sph.trading_date),
    sph.ticker_symbol
order by
    trading_year,
    sph.ticker_symbol


--calculate teh count of stocks in each subsector of the economy

select
    sf.subsector_id,
    count(*)
from
    endeavour.stock_fundamentals sf
group by sf.subsector_id
order by sf.subsector_id



-------ASSESSMENT ----
---1--Get min, max, avg close price for each ticker for the year 2022"


select
    sph.ticker_symbol,
    round(min(sph.close_price )::numeric,2) as Min_close_price,
    round( max(sph.close_price )::numeric,2) as max_close_price,
    round(avg(sph.close_price)::numeric,2) as avg_close_price
from
    endeavour.stocks_price_history sph
where
    extract( year from sph.trading_date )=2022
group by
    sph.ticker_symbol


---2--
----- For each year, get the stock with highest close price
select
    distinct on (extract ( year from sph.trading_date))
    extract (year from sph.trading_date)as stock_year,
    sph.ticker_symbol,
    sph.close_price
from
    endeavour.stocks_price_history sph
order by
    stock_year,
    sph.close_price desc