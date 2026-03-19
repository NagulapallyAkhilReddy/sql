--read 4 columns from the stock fundamentals table
select
    sf.ticker_symbol,
    sf.sector_id,
    sf.subsector_id,
    sf.market_cap
from
    endeavour.stock_fundamentals sf


--get apple's record from the stock fundamentals table
select
    sf.ticker_symbol,
    sf.sector_id,
    sf.subsector_id,
    endeavour.format_money(sf.market_cap)
from
    endeavour.stock_fundamentals sf
where
    sf.ticker_symbol!=UPPER('aapl') --databases are case sensitive



--select all records from stock fundamentals belonging to subsector 326
select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.subsector_id = 326



--get records for apple and amd from the stocks fundamentals table - First way

select
    sf.ticker_symbol,
    sf.sector_id,
    sf.subsector_id,
    sf.market_cap
from
    endeavour.stock_fundamentals sf
where
    sf.ticker_symbol = UPPER('aapl')
   or sf.ticker_symbol = UPPER('amd')


--get records for apple and amd from the stocks fundamentals table - Second way
select
    sf.ticker_symbol,
    sf.sector_id,
    sf.subsector_id,
    sf.market_cap
from
    endeavour.stock_fundamentals sf
where
    sf.ticker_symbol in ('AAPL','AMD') --list of strings/varchar


--get all stocks whose market cap is between 10B and 100B - first way

select
    sf.ticker_symbol,
    sf.sector_id,
    sf.subsector_id,
    sf.market_cap
from
    endeavour.stock_fundamentals sf
where
    sf.market_cap>10000000000 and sf.market_cap<100000000000



--get all stocks whose market cap is between 10B and 100B - second way


select
    sf.ticker_symbol,
    sf.sector_id,
    sf.subsector_id,
    sf.market_cap
from
    endeavour.stock_fundamentals sf
where
    sf.market_cap between 10000000000 and 100000000000


--get all stocks whose current ratio is null

select
    *
from
    endeavour.stock_fundamentals sf
where sf.current_ratio is not null

--get all stocks whose current ratio is between 1.3 and 2.5
select
    sf.ticker_symbol,
    sf.sector_id,
    sf.subsector_id,
    sf.market_cap
from
    endeavour.stock_fundamentals sf
where
    sf.current_ratio between 1.3 and 2.5


--get all stocks whose current ratio is between 1.3 and 2.5 and belonging to healthcare sector


select
    sf.ticker_symbol,
    sf.sector_id,
    sf.subsector_id,
    sf.market_cap
from
    endeavour.stock_fundamentals sf
where
    sf.sector_id =34
  and
    sf.current_ratio between 1.3 and 2.5
order by
    sf.ticker_symbol desc


--- order by using multiple columns


select
    *
from
    endeavour.subsector_lookup sl
order by
    sl.sector_id,
    sl.subsector_id desc


select
    *
from
    endeavour.subsector_lookup sl
order by
    sl.sector_id,
    sl.subsector_name desc



--Bad example

select
    *
from
    endeavour.stock_fundamentals sf
order by
    sf.market_cap desc,
    sf.current_ratio --unnessasary



--get top 10 stocks by market cap

select
    *
from
    endeavour.stock_fundamentals sf
order by
    sf.market_cap desc
    limit 10    -- cut the result set to 10 rows (Oracle - fetch first 10 rows only)


--get top 5 healthcare stocks by market cap


select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.sector_id=34
order by
    sf.market_cap desc
    limit 5


--aggregate function example
--get average market cap of healthcare stocks
select
--                   sf.ticker_symbol,
--                   sf.market_cap,
--                   sf.sector_id
count(*) as Healthcare_count,
round(avg(sf.market_cap ),2) as Avg_market_cap, -- column alias, -- computed column
max(sf.current_ratio ) as Max_cr
from
    endeavour.stock_fundamentals sf
where
    sf.sector_id=34



-----ASSESSMENT-----
---1--- get all records from stock fundamentals table whose current ratio is greater than 3
--and market cap is less than 500 million usd
select
    *
from
    endeavour.stock_fundamentals sf
where
    sf.current_ratio >3 and sf.market_cap <500000000



---2---get count of records, sum of market cap and avg of current ratio of stocks whose current
--ratio is greater than 3 and market cap is less than 500 million USD
select
    count(*) as no_of_records,
    sum(sf.market_cap) as Sum_of_market_cap,
    avg(sf.current_ratio) as Avg_cr
from
    endeavour.stock_fundamentals sf
where
    sf.current_ratio >3
  and
    sf.market_cap <500000000
                     






