-- practice session
--read 4 colums from the stock fundamentals table
select
    sf.ticker_symbol,
    sf.current_ratio,
    sf.market_cap ,
    sf.sector_id
from
    endeavour.stock_fundamentals sf


--get apple's record from the stock fundamentals table

select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.ticker_symbol ='AAPL'

--select all records from stock fundamentals belonging to subsector 326

select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.subsector_id =326

--get records for apple and amd from the stocks fundamentals table - First way

select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.ticker_symbol in ('AAPL','AMD')

--get all stocks whose market cap is between 10B and 100B - first way

select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.market_cap between 10000000000 and 100000000000

--get all stocks whose current ratio is null

select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.current_ratio is null


--get all stocks whose current ratio is between 1.3 and 2.5


select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.current_ratio between 1.3 and 2.5


--get all stocks whose current ratio is between 1.3 and 2.5 and belonging to healthcare sector


select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.current_ratio between 1.3 and 2.5
  and sf.sector_id =34

--- order by using multiple columns

select
    *
from
    endeavour.stock_fundamentals sf
order by
    sf.sector_id,
    sf.subsector_id


--get top 10 stocks by market cap

select
    *
from
    endeavour.stock_fundamentals sf
order by
    sf.market_cap desc
    limit 10

--aggregate function example
--get average market cap of healthcare stocks


select
    avg(sf.market_cap ) as Avg_market_cap
from
    endeavour.stock_fundamentals sf
where
    sf.sector_id=34

---- get all records from stock fundamentals table whose current ratio is greater than 3
--and market cap is less than 500 million usd
select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.current_ratio >3
  and sf.market_cap <500000000

--get count of records, sum of market cap and avg of current ratio of stocks whose current
--ratio is greater than 3 and market cap is less than 500 million USD



select
    count(*) as total_no_of_records,
    sum(sf.market_cap ),
    avg(sf.current_ratio )
from
    endeavour.stock_fundamentals sf
where
    sf.current_ratio >3
  and sf.market_cap <500000000


---get stocks by market cap ranks from 5 to 9


select
    *
from
    endeavour.stock_fundamentals sf
order by
    sf.market_cap desc
offset 4
    limit 5

---like clause example - fuzzy string search


select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.ticker_symbol like '_M_T%'
order by
    sf.ticker_symbol

---find total number of stocks traded in our database  -- query 1

select
    count(distinct(sph.ticker_symbol) ) as total_no_of_stocks
from
    endeavour.stocks_price_history sph

----find the oldest trading date from our database

select
    sph.trading_date
from
    endeavour.stocks_price_history sph
order by
    sph.trading_date
    limit 1


----
select
    min(sph.trading_date )
from
    endeavour.stocks_price_history sph


---             ---How many trading dates are there in our database
select
    count(distinct(sph.trading_date) )
from
    endeavour.stocks_price_history sph


--Strategy 1 to deal with dates - using to_date function
--Get  the stock price history for apple on june 21, 2024


select
    *
from
    endeavour.stocks_price_history sph
where
    sph.ticker_symbol ='AAPL'
  and extract( year from sph.trading_date )=2024
  and extract(month from sph.trading_date )=06
  and extract(day from sph.trading_date )=21

select
    *
from
    endeavour.stocks_price_history sph
where
    sph.ticker_symbol ='AAPL'
  and sph.trading_date =to_date('21-2024-06','dd-yyyy-MM')

--Get the stock price history for apple from june 21, 2024 to july 3, 2024
select
    *
from
    endeavour.stocks_price_history sph
where
    sph.ticker_symbol ='AAPL'
  and sph.trading_date between to_date('21-2024-06','dd-yyyy-MM') and to_date('03-2024-07','dd-yyyy-MM')

--get the stock price history for apple for thr last 250 days

select
    sph.trading_date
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
    sph.ticker_symbol ='AAPL'
  and  ((sph.trading_date between  to_date('21-2024-06','dd-yyyy-MM') and to_date('03-2024-07','dd-yyyy-MM'))
    or sph.trading_date = to_date('08-13-2024','MM-dd-yyyy'))


--------------


select
    *
from
    endeavour.stocks_price_history sph
where
    ((sph.trading_date between to_date('2024-06-21','yyyy-MM-dd') and to_date('2024-07-03','yyyy-MM-dd'))
        or sph.trading_date = to_date('2024-08-13','yyyy-MM-dd'))
  and sph.ticker_symbol ='AAPL'


----                --get the count of stocks that existed in 1962
select
    count(distinct(sph.ticker_symbol))
from
    endeavour.stocks_price_history sph
where
    extract (year from sph.trading_date )=1962


--for the year 2022, get teh stock which had the biggest price drop happend
-- stocks price history
--price drop - a stock closes lower than it opens (OPEN_PRICE>CLOSE_PRICE), price drop =(open_price - close_price)


select
    sph.ticker_symbol ,
    ((sph.open_price -sph.close_price)/sph.open_price )*100 as price_drop
from
    endeavour.stocks_price_history sph
where
    extract ( year from sph.trading_date )= 2022
order by
    price_drop desc
    limit 1

---     --for the year 2022, find the avg close price for each stock


select
    avg(sph.close_price ) as avg_cp
from
    endeavour.stocks_price_history sph
where
    extract (year from sph.trading_date)=2022
group by
    sph.ticker_symbol
--                  order by avg_cp desc


---get the number of stocks in each sector with the sector name


select
    sl.sector_name ,
    count(* ) as no_of_stocks
from
    endeavour.stock_fundamentals sf
        join endeavour.sector_lookup sl on sf.sector_id =sl.sector_id
group by
    sf.sector_id
order by
    no_of_stocks


--------------  join sector_lookup and subsector_lookup
select
    sl.sector_id,
    sl.sector_name ,
    sl2.subsector_id ,
    sl2.subsector_name
from
    endeavour.sector_lookup sl
        join endeavour.subsector_lookup sl2 on sl.sector_id =sl2.sector_id




-- join subsector lookup with stock fundamentals
select
    *
from
    endeavour.subsector_lookup sl
        join endeavour.stock_fundamentals sf on sl.sector_id =sf.sector_id


---sector id, no _of subsectors---
select
    sl.sector_id ,
--                              sl.subsector_id ,
    count(*) as no_of_sub_sectors
from
    endeavour.subsector_lookup sl
group by
    sl.sector_id


--- Get the stock price history for Aug 2021 for the stock with the highest Current Ratio


select
    sph.*,
    sf.current_ratio
from
    endeavour.stocks_price_history sph
        join endeavour.stock_fundamentals sf on sph.ticker_symbol = sf.ticker_symbol
where
--                                   extract (year from sph.trading_date )=2021
--                                   and extract(month from sph.trading_date )=08
sf.current_ratio is not null
order by
    sf.current_ratio desc
    limit 1



select
    sph.*
--                                sf.current_ratio
from
    endeavour.stocks_price_history sph
--                                   join endeavour.stock_fundamentals sf on sph.ticker_symbol = sf.ticker_symbol
where
    extract (year from sph.trading_date )=2023
  and extract(month from sph.trading_date )=08
--                                   and sf.current_ratio is not null
  and sph.ticker_symbol ='CMTG'
--                                order by
--                                    sf.current_ratio desc




----SUB QUERY--- EXAMPLE---

select
    sph.*
--                                sf.current_ratio
from
    endeavour.stocks_price_history sph
where
    extract (year from sph.trading_date )=2023
  and extract(month from sph.trading_date )=08
  and sph.ticker_symbol =(select
                              sf.ticker_symbol
                          from
                              endeavour.stocks_price_history sph
                                  join endeavour.stock_fundamentals sf on sph.ticker_symbol = sf.ticker_symbol
                          where
                              sf.current_ratio is not null
                          order by
                              sf.current_ratio desc
    limit 1)
--
-- Get the Top 10 highest market cap stocks, with their Ticker names, Sector and Sub-Sector names

select
    sf.ticker_symbol ,
    sl.ticker_name ,
    sl2.sector_name ,
    sl3.subsector_name ,
    sf.market_cap
from
    endeavour.stock_fundamentals sf
        join endeavour.stocks_lookup sl on sf.ticker_symbol=sl.ticker_symbol
        join endeavour.sector_lookup sl2 on sf.sector_id =sl2.sector_id
        join endeavour.subsector_lookup sl3 on sf.subsector_id =sl3.subsector_id
order by
    sf.market_cap desc
    limit 10

--Find 2 stocks that have the same current ratio

select
    sf.ticker_symbol ,
    sf2.ticker_symbol ,
    sf.current_ratio ,
    sf2.current_ratio
from
    endeavour.stock_fundamentals sf,
    endeavour.stock_fundamentals sf2
where
    sf.current_ratio = sf2.current_ratio
  and sf.ticker_symbol !=sf2.ticker_symbol
                                          and sf.ticker_symbol >sf2.ticker_symbol

--- Find the combination of stocks which closed at the same price on the same day in 2022


select
    sph.ticker_symbol ,
    sph2.ticker_symbol ,
    sph.trading_date ,
    sph2.trading_date ,
    sph.close_price ,
    sph2.close_price
from
    endeavour.stocks_price_history sph
        join endeavour.stocks_price_history sph2 on sph.close_price =sph2.close_price
        and extract(year from sph.trading_date )=2022
where
    sph.trading_date =sph2.trading_date
  and sph.ticker_symbol !=sph2.ticker_symbol
                                        and sph.ticker_symbol >sph2.ticker_symbol
order by
    sph.ticker_symbol
                                        