----day 4----
--self join--
---find the combination of stocks which closed at the same price on the same day in 2022

select
    sph.ticker_symbol as t1_ticker_symbol,
    sph2.ticker_symbol as t2_ticker_symbol,
    sph.trading_date as t1_date,
    sph2.trading_date as t2_date,
    sph.close_price as t1_close_price,
    sph2.close_price as t2_close_price
from
    endeavour.stocks_price_history sph
        join endeavour.stocks_price_history sph2 on sph.close_price =sph2.close_price
where
    extract(year from sph.trading_date )=2022
  and sph.trading_date =sph2.trading_date
  and sph.ticker_symbol !=sph2.ticker_symbol
order by
    sph.trading_date



---find stocks that have same current ratio--
select
    sf.ticker_symbol ,
    sl.ticker_name ,
    sf2.ticker_symbol ,
    sl2.ticker_name,
    sf.current_ratio ,
    sf2.current_ratio
from
    endeavour.stock_fundamentals sf
        join endeavour.stock_fundamentals sf2 on sf.current_ratio =sf2.current_ratio
        join endeavour.stocks_lookup sl on sf.ticker_symbol =sl.ticker_symbol
        join endeavour.stocks_lookup sl2 on sf2.ticker_symbol =sl2.ticker_symbol
where
    sf.ticker_symbol >sf2.ticker_symbol
--                       sf.ticker_symbol !=sf2.ticker_symbol
  and sf.current_ratio is not null
order by
    sf.ticker_symbol ,
    sf2.ticker_symbol


--get all stocks from stocks lookup table not present in total market stocks table --using subquery
select
    *
from
    endeavour.stocks_lookup sl
where
    sl.ticker_symbol not in (
        select
            tms.ticker_symbol
        from
            endeavour.total_market_stocks tms )


---get the stock price history in nov 2013 for all stocks whose current ratio is greater than 10 --using subquery
select
    *
from
    endeavour.stocks_price_history sph
where
    extract(year from sph.trading_date )=2013
  and extract(month from sph.trading_date )=11
  and sph.ticker_symbol in (
    select
        sf.ticker_symbol
    from
        endeavour.stock_fundamentals sf
    where
        sf.current_ratio >10
      and sf.current_ratio is not null)

---get the stock price history in nov 2013 for all stocks whose current ratio is greater than 10 --using subquery to define a computed column


select
    X.current_ratio,
    sph.*
from
    endeavour.stocks_price_history sph
        join (select
                  sf.ticker_symbol ,
                  sf.current_ratio
              from
                  endeavour.stock_fundamentals sf
              where
                  sf.current_ratio >10
                and sf.current_ratio is not null) as X on sph.ticker_symbol =X.ticker_symbol
where
    extract(year from sph.trading_date )=2013
  and extract(month from sph.trading_date )=11
order by X.current_ratio


         ------------------using 'with'---
         ---get the stock price history in nov 2013 for all stocks whose current ratio is greater than 10 --using subquery to define a computed column
         --computed table expression---

    with X as (select
                                            sf.ticker_symbol ,
                                            sf.current_ratio ,
                                            sf.sector_id ,
                                            sf.subsector_id
                                         from
                                            endeavour.stock_fundamentals sf
                                         where
                                            sf.current_ratio >10
                                            and sf.current_ratio is not null)
select
    sph.ticker_symbol ,
    sph.trading_date ,
    (select sl.ticker_name from endeavour.stocks_lookup sl where sl.ticker_symbol =sph.ticker_symbol ),
    (select sl.sector_name  from endeavour.sector_lookup sl where sl.sector_id =X.sector_id ),
    (select sl.subsector_name  from endeavour.subsector_lookup sl where sl.subsector_id =X.subsector_id ),
    X.current_ratio,
    sph.open_price ,
    sph.close_price
from
    endeavour.stocks_price_history sph
        join X on sph.ticker_symbol =X.ticker_symbol
where
    extract(year from sph.trading_date )=2013
  and extract(month from sph.trading_date )=11
order by X.current_ratio


         ---get the stock price history for july 2022 for the stock with the highest current ratio

    with TopCR_Table as ( select
                 sf.ticker_symbol ,
                 sf.current_ratio ,
                 sf.sector_id ,
                 sl2.sector_name ,
                 sf.subsector_id ,
                 sl3.subsector_name
              from
                  endeavour.stock_fundamentals sf
                  join endeavour.stocks_lookup sl on sl.ticker_symbol =sf.ticker_symbol
                  join endeavour.sector_lookup sl2 on sl2.sector_id =sf.sector_id
                  join endeavour.subsector_lookup sl3 on sl3.subsector_id =sf.subsector_id
             where sf.current_ratio is not null
             order by current_ratio desc
             limit 1)
select
    tct.*,
    sph.*
from
    endeavour.stocks_price_history sph
        join TopCR_Table as tct on sph.ticker_symbol =tct.ticker_symbol
where
    extract(year from sph.trading_date )=2022
  and extract(month from sph.trading_date )=07



  ----just for my clarity---
    with tct as ( select
                 sf.ticker_symbol ,
                 sf.current_ratio ,
                 sf.sector_id ,
                 sf.subsector_id
              from
                  endeavour.stock_fundamentals sf
             where sf.current_ratio is not null
             order by current_ratio desc
             limit 1)
select
    *
from
    endeavour.stocks_price_history sph
        join tct on sph.ticker_symbol =tct.ticker_symbol
where
    extract(year from sph.trading_date )=2016
  and extract(month from sph.trading_date )=10

--doubt--
-----query attempting to accomplish the above requirement using join---

----------find the ticker that had the highest current ratio in oct 2016 and get its price story

select
    sf.ticker_symbol ,
    sf.current_ratio ,
    sph.*
from
    endeavour.stocks_price_history sph
--                     join endeavour.stocks_lookup sl on sph.ticker_symbol =sl.ticker_symbol
        join endeavour.stock_fundamentals sf on sph.ticker_symbol =sf.ticker_symbol
where
    sf.current_ratio is not null
  and extract(year from sph.trading_date )=2016
  and extract(month from sph.trading_date )=10
order by
    sf.current_ratio  desc
    limit 1

---get the stock price history for march 2015 for the stock with the second highest market cap now---

-- my solutiom
select
    *
from
    endeavour.stocks_price_history sph
where
    extract(year from sph.trading_date )=2015
  and extract(month from sph.trading_date )=03

select
    sf.ticker_symbol ,
    sf.market_cap
from
    endeavour.stock_fundamentals sf
order by
    sf.market_cap desc
offset 1
    limit 1


--my solution end


with SecondMktCP_table as (
    select
    sf.ticker_symbol
    from
    endeavour.stock_fundamentals sf
    where
    sf.market_cap <(select max(sf2.market_cap ) from endeavour.stock_fundamentals sf2 )
    order by
    sf.market_cap desc
    limit 1
    )
select
    *
from
    endeavour.stocks_price_history sph
        join SecondMktCP_table as smct on smct.ticker_symbol =sph.ticker_symbol
where
    extract(year from sph.trading_date )=2015
  and extract(month from sph.trading_date )=03

  -----
  --for each year , get the stock with hisghest close price

--               select distinct on(extract(year from sph.trading) )






  --for each year , get the stock with hisghest close price -- using CTE
    with yearly_maxcp_table as(
            select
                 extract(year from sph.trading_date) as tradingyear,
                 max(sph.close_price) as MAX_cp
             from
                  endeavour.stocks_price_history sph
             group by
                 extract(year from sph.trading_date)
             order by
                  Tradingyear desc
           )
select
    ymt.tradingyear,
    sph.ticker_symbol,
    sph.trading_date,
    round(ymt.max_cp::numeric,2) as rounded_maxcp
from
    endeavour.stocks_price_history sph
        join yearly_maxcp_table as ymt on sph.close_price=ymt.max_cp
where
    extract(year from sph.trading_date)=ymt.tradingyear
order by
    ymt.tradingyear desc,
    rounded_maxcp desc



