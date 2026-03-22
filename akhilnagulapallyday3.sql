---------day 3--------------
--full join---
select
    tms.ticker_symbol as t1_symbol,
    tms.ticker_name as t1_name,
    sl.ticker_symbol as t2_symbol,
    sl.ticker_name as t2_name
from
    endeavour.total_market_stocks tms
        full join endeavour.stocks_lookup sl on tms.ticker_symbol = sl.ticker_symbol



--left join example
select
    tms.ticker_symbol as t1_symbol,
    tms.ticker_name as t1_name,
    sl.ticker_symbol as t2_symbol,
    sl.ticker_name as t2_name
from
    endeavour.total_market_stocks tms
        left join endeavour.stocks_lookup sl on tms.ticker_name =sl.ticker_name

--right join

select
    tms.ticker_symbol as t1_symbol,
    tms.ticker_name as t1_name,
    sl.ticker_symbol as t2_symbol,
    sl.ticker_name as t2_name
from
    endeavour.total_market_stocks tms
        right join endeavour.stocks_lookup sl on tms.ticker_name =sl.ticker_name

--inner join/natural join

select
    tms.ticker_symbol as t1_symbol,
    tms.ticker_name as t1_name,
    sl.ticker_symbol as t2_symbol,
    sl.ticker_name as t2_name,
    concat(sl.ticker_name,' | ' ,tms.ticker_name ) as concat_name
from
    endeavour.total_market_stocks tms
        join endeavour.stocks_lookup sl on tms.ticker_symbol =sl.ticker_symbol



---inner/natural join ---syntax 2
select
    tms.ticker_symbol as t1_symbol,
    tms.ticker_name as t1_name,
    sl.ticker_symbol as t2_symbol,
    sl.ticker_name as t2_name,
    concat(sl.ticker_name,' | ' ,tms.ticker_name ) as concat_name
from
    endeavour.total_market_stocks tms,
    endeavour.stocks_lookup sl
where
    tms.ticker_symbol  =sl.ticker_symbol


---print the market cap, the stock name,sector name, subsector name for apple stock

select
    sf.ticker_symbol,
    sl.ticker_name,
    sf.market_cap
from
    endeavour.stock_fundamentals sf,
    endeavour.stocks_lookup sl
where
    sf.ticker_symbol in ('AAPL','MSFT') -- there is a possibility of cartician product ( wrong o/p)
  and sf.ticker_symbol = sl.ticker_symbol  -- when we comment this line -- cartician product will occur


---
--using join --
select
    sf.ticker_symbol,
    sl.ticker_name,
    sf.market_cap
from
    endeavour.stock_fundamentals sf
        join endeavour.stocks_lookup sl on sf.ticker_symbol = sl.ticker_symbol
where
    sf.ticker_symbol= 'AAPL'


---- 4 tables, 3 joins -- syntax 1
select
    sf.ticker_symbol,
    sl.ticker_name,
    sl2.sector_name,
    sl3.subsector_name,
    sf.market_cap
from
    endeavour.stock_fundamentals sf
        join endeavour.stocks_lookup sl on sf.ticker_symbol = sl.ticker_symbol
        join endeavour.sector_lookup sl2 on sf.sector_id =sl2.sector_id
        join endeavour.subsector_lookup sl3 on sf.subsector_id =sl3.subsector_id
where
    sf.ticker_symbol= 'AAPL'


--syntax 2--

select
    sl.ticker_symbol,
    sl.ticker_name,
    sl2.sector_id,
    sl3.subsector_name ,
    sf.market_cap
from
    endeavour.stock_fundamentals sf ,
    endeavour.stocks_lookup sl ,
    endeavour.sector_lookup sl2 ,
    endeavour.subsector_lookup sl3
where
    sf.ticker_symbol = 'AAPL'
  and sf.ticker_symbol = sl.ticker_symbol
  and sf.sector_id = sl2.sector_id
  and sf.subsector_id =sl3.subsector_id



----get the price history for apple for june 2021 along with it stockname,sector and subsector name


select
    sf.ticker_symbol,
    sl3.ticker_name ,
    sl2.subsector_name ,
    sl.sector_name,
    sph.trading_date,
    sph.close_price
from
    endeavour.stock_fundamentals sf,
    endeavour.sector_lookup sl,
    endeavour.subsector_lookup sl2,
    endeavour.stocks_lookup sl3,
    endeavour.stocks_price_history sph
where
    sf.ticker_symbol ='AAPL'
  and sf.sector_id =sl.sector_id
  and sf.subsector_id =sl2.subsector_id
  and sf.ticker_symbol =sl3.ticker_symbol
  and sl3.ticker_symbol =sph.ticker_symbol
  and extract(year from sph.trading_date) =2021
  and extract(month from sph.trading_date )=06



----get the price history for apple for june 2021 along with it stockname,sector and subsector name and also print company address


select
    sf.ticker_symbol,
    sl3.ticker_name ,
    sl2.subsector_name ,
    sl.sector_name,
    CONCAT(cl.address,'',cl.city,'',cl.state,'',cl.zip,'',cl.country ),
    sph.trading_date,
    sph.close_price
from
    endeavour.stock_fundamentals sf,
    endeavour.sector_lookup sl,
    endeavour.subsector_lookup sl2,
    endeavour.stocks_lookup sl3,
    endeavour.stocks_price_history sph,
    endeavour.company_locations cl
where
    sf.ticker_symbol ='AAPL'
  and sf.sector_id =sl.sector_id
  and sf.subsector_id =sl2.subsector_id
  and sf.ticker_symbol =sl3.ticker_symbol
  and sl3.ticker_symbol =sph.ticker_symbol
  and extract(year from sph.trading_date) =2021
  and extract(month from sph.trading_date )=06
  and sl3.ticker_symbol =cl.ticker_symbol



----using join----

select
    sf.ticker_symbol,
    sl3.ticker_name ,
    sl2.subsector_name ,
    sl.sector_name,
    CONCAT(cl.address,'',cl.city,'',cl.state,'',cl.zip,'',cl.country ),
    sph.trading_date,
    sph.close_price
from
    endeavour.stock_fundamentals sf
        join endeavour.sector_lookup sl on sf.sector_id =sl.sector_id
        join endeavour.subsector_lookup sl2 on sf.subsector_id =sl2.subsector_id
        join endeavour.stocks_lookup sl3 on sf.ticker_symbol =sl3.ticker_symbol
        join endeavour.stocks_price_history sph on sl3.ticker_symbol =sph.ticker_symbol
        join endeavour.company_locations cl on sl3.ticker_symbol =cl.ticker_symbol
where
    sf.ticker_symbol ='AAPL'
  and extract(year from sph.trading_date) =2021
  and extract(month from sph.trading_date )=06


---get the number of stocks in each sector with the sector name


select
    sf.sector_id,
    count(*) as stocks_count
from
    endeavour.stock_fundamentals sf
group by
    sf.sector_id
order by stocks_count


----
select
    sl.sector_name,
    count(*) as stocks_count
from
    endeavour.stock_fundamentals sf
        join endeavour.sector_lookup sl on sf.sector_id =sl.sector_id
group by
    sl.sector_name
order by stocks_count desc



--- calculate the total no of trading  days on each stock name

select
    sl.ticker_name,
    count(*) as trading_days
from
    endeavour.stocks_price_history sph
        join endeavour.stocks_lookup sl  on sl.ticker_symbol =sph.ticker_symbol
group by
    sl.ticker_name
order by
    trading_days desc,
    sl.ticker_name


----Get stock price history in nov 2013 for all sotcks whose current ratio is greater than 10
--my solution---
select
    sf.ticker_symbol,
    sf.current_ratio,
    sph.*
from
    endeavour.stocks_price_history sph
        join endeavour.stocks_lookup sl on sph.ticker_symbol = sl.ticker_symbol
        join endeavour.stock_fundamentals sf on sl.ticker_symbol = sf.ticker_symbol
where
    sf.current_ratio >10
  and extract (year from sph.trading_date )= 2013
  and extract ( month from sph.trading_date )= 11
  and sf.current_ratio is not null
order by
    sf.current_ratio

---

--sir's versiuon---
select
    sf.ticker_symbol,
    sf.current_ratio,
    sph.*
from
    endeavour.stocks_price_history sph
        join endeavour.stock_fundamentals sf on sph.ticker_symbol = sf.ticker_symbol
where
    sf.current_ratio >10
  and extract (year from sph.trading_date )= 2013
  and extract ( month from sph.trading_date )= 11
order by
    sf.current_ratio



-----assessment-----
-- Get the Top 10 highest market cap stocks, with their Ticker names, Sector and Sub-Sector names

select
    sl.ticker_name,
    sf.market_cap,
    sl2.sector_name ,
    sl3.subsector_name
from
    endeavour.stock_fundamentals sf
        join endeavour.stocks_lookup sl on sf.ticker_symbol = sl.ticker_symbol
        join endeavour.sector_lookup sl2 on sf.sector_id =sl2.sector_id
        join endeavour.subsector_lookup sl3 on sf.subsector_id =sl3.subsector_id
order by
    sf.market_cap desc
    limit 10
             