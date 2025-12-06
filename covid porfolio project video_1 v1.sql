-- see type  of columns  for coviddeath table 

exec sp_help "CovidDeaths" 

-- change some columns type to int 

alter table CovidDeaths
alter column  total_cases int

alter table CovidDeaths
alter column  new_cases int

alter table CovidDeaths
alter column  total_deaths  int 

alter table CovidDeaths
alter column  new_deaths  int 


--  total cases vs total deaths   for each country

select location , date , total_cases , total_deaths , population 
from CovidDeaths
order by 1,2


select location , max(total_cases) as max_total_cases  ,
                  max(total_deaths) as max_total_deaths , 
                  (max(total_deaths) * 1.0 / nullif( max(total_cases), 0))* 100  as 'deaths %' 
from CovidDeaths
group by location 
order by location 



-- show total cases vs population 

select location, date  ,total_cases , population ,  (total_cases / population ) as case_per 
from CovidDeaths
order by location , date 


--  the continent for each  country  

select distinct location, continent 
from CovidDeaths
where location not in ( 
select distinct continent 
from CovidDeaths  
where continent is not null) and not  location = 'world' and continent is not null 
order by location 
---       


-- countries with highiest infac. compare to population  ( order by location,population) 

select location,population , max(total_cases) as high_infac , 
                (max(total_cases)/population) *100 as per_infac_population 
from CovidDeaths

where location not in ( 
select distinct continent 
from CovidDeaths  
where continent is not null) and not  location = 'world' and continent is not null 

group by location , population 
order by  1,2


--  countries with highiest infac. compare to population  ( order by per_infac_population  desc ) 

select location ,population , max(total_cases) as high_infac , 
                (max(total_cases)/population) *100 as per_infac_population 
from CovidDeaths

where location not in ( 
select distinct continent 
from CovidDeaths  
where continent is not null) and not  location = 'world' and continent is not null 

group by location , population 
order by per_infac_population  desc 



-- hightiest death for each country 

select location ,population  , max(total_deaths) as high_deaths            
from CovidDeaths
where  location not in ( select distinct continent from CovidDeaths  where continent is not null) and not  location = 'world' and continent is not null
group by location  ,population
order by location 
 


-- globel death number 
with death_per_count as 
(

select location ,population  , max(total_deaths) as high_deaths            
from CovidDeaths
where  location not in ( select distinct continent from CovidDeaths  where continent is not null) and not  location = 'world' and continent is not null
group by location  ,population

)
select sum(population) as global_population , sum(high_deaths ) as global_death ,100 * ( sum(high_deaths ) / sum(population)) global_death_per
from death_per_count


-- ------------------------

-- see columns type for covidvaccination 
exec sp_help "Covidvaccinations" 


--- ---------------------------------



-----   in both of these  bolow queries  
-----   we can see the data (covidvacciantion) has some issues in location and continent columns 


select distinct continent 
from CovidVaccinations
order by 1

 
select distinct location  
from CovidVaccinations
where continent is null 
order by 1 


-- looking for  population vs vaccinations

select dea.continent, dea.location , dea.date, dea.population, vac.new_vaccinations  
from CovidDeaths dea
join CovidVaccinations vac
    on dea.location = vac.location 
    and dea.date = vac.date 
where  dea.location not in ( select distinct continent from CovidDeaths  where continent is not null) and not  dea.location = 'world' and dea.continent is not null
order by 2,3


select dea.continent, dea.location , dea.date, dea.population, vac.new_vaccinations ,
       sum(convert(int ,vac.new_vaccinations )) over (partition by dea.location  order by dea.location , dea.date ) as rolling_people_vacci 
from CovidDeaths dea
join CovidVaccinations vac
    on dea.location = vac.location 
    and dea.date = vac.date 
where  dea.location not in ( select distinct continent from CovidDeaths  where continent is not null) and not  dea.location = 'world' and dea.continent is not null
order by 2,3


-- ----

with vac_per_pop as 
(
select dea.continent, dea.location , dea.date, dea.population as pop , vac.new_vaccinations  ,
       sum(convert(int ,vac.new_vaccinations )) over (partition by dea.location  order by dea.location , dea.date ) as rolling_people_vacci 
from CovidDeaths dea
join CovidVaccinations vac
    on dea.location = vac.location 
    and dea.date = vac.date 
where  dea.location not in ( select distinct continent from CovidDeaths  where continent is not null) and not  dea.location = 'world' and dea.continent is not null
)
select  * ,( rolling_people_vacci/ pop ) *100 vac_per 
from vac_per_pop

-- note : we can use :   cast(column as int ) or convert (int , column)
































