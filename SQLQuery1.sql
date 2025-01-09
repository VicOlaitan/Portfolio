
Select *
From PortfolioProject..['covid deaths$']
Where continent is not null
order by 3,4

select location, date, total_cases, new_cases,total_deaths, population
From PortfolioProject..['covid deaths$']
order by 1,2

select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
From PortfolioProject..['covid deaths$']
Where location like '%nigeria%'
order by 1,2

--Total cases vs Population
select location, date, total_cases, population, (total_cases/population)*100 as InfectedPercentage
From PortfolioProject..['covid deaths$']
Where location like '%nigeria%'
order by 1,2 

--Highest % infection rate compared to population
Select location, population, Max(total_cases) as HighestInfectionCount, max(total_cases/population)*100 as InfectedPercentage
From PortfolioProject..['covid deaths$']
--Where location like '%nigeria%'
Group by location, population
order by InfectedPercentage desc


--countries with highest geath count/population
Select location, Max(Cast(total_deaths as int)) as TotalDeathcount
From PortfolioProject..['covid deaths$']
--Where location like '%nigeria%'
Where continent is not null
Group by location
order by TotalDeathcount desc

--BY CONTINENTS DeathCount
Select location, Max(Cast(total_deaths as int)) as TotalDeathcount
From PortfolioProject..['covid deaths$']
--Where location like '%nigeria%'
Where continent is null
Group by location
order by TotalDeathcount desc

Select continent, Max(Cast(total_deaths as int)) as TotalDeathcount
From PortfolioProject..['covid deaths$']
--Where location like '%nigeria%'
Where continent is not null
Group by continent
order by TotalDeathcount desc

-- Global numbers
select date, Sum(new_cases) as NewCases,Sum(Cast(new_deaths as int)) as NewDeaths, Sum(Cast(new_deaths as int))/Sum(new_cases)*100 as DeathPercentage
From PortfolioProject..['covid deaths$']
--Where location like '%nigeria%'
Where continent is not NULL
Group by date
order by 1,2

select Sum(new_cases) as NewCases,Sum(Cast(new_deaths as int)) as NewDeaths, Sum(Cast(new_deaths as int))/Sum(new_cases)*100 as DeathPercentage
From PortfolioProject..['covid deaths$']
--Where location like '%nigeria%'
Where continent is not NULL
--Group by date
order by 1,2
 
--Total population vs vaccinations
Select *
From PortfolioProject..['covid deaths$'] dae
Join PortfolioProject..['Covid vaccinations$'] vac
	on dae.location = vac.location
	and dae.date = vac.date 

Select dae.continent, dae.location, dae.date, dae.population,vac.new_vaccinations, 
Sum(Cast(vac.new_vaccinations as bigint)) OVER (Partition by dae.Location order by 
dae.location, dae.date) as RollingVaccinated
From PortfolioProject..['covid deaths$'] dae
Join PortfolioProject..['Covid vaccinations$'] vac
	on dae.location = vac.location
	and dae.date = vac.date 
where dae.continent is not null
order by 2,3

---USE CTE
With PopvsVac (Continent, Location, Date, Population, new_vaccinations, RollingVaccinated)
as
(
Select dae.continent, dae.location, dae.date, dae.population,vac.new_vaccinations, 
Sum(Cast(vac.new_vaccinations as bigint)) OVER (Partition by dae.Location order by 
dae.location, dae.date) as RollingVaccinated
From PortfolioProject..['covid deaths$'] dae
Join PortfolioProject..['Covid vaccinations$'] vac
	on dae.location = vac.location
	and dae.date = vac.date 
where dae.continent is not null
--order by 2,3
)
Select *, (RollingVaccinated/Population)*100 as VaccinatedPercentage
From PopvsVac



--TEMP TABLE
Drop table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
new_vaccination numeric,
RollingVaccinated numeric
)

Insert into #PercentPopulationVaccinated
Select dae.continent, dae.location, dae.date, dae.population,vac.new_vaccinations, 
Sum(Cast(vac.new_vaccinations as bigint)) OVER (Partition by dae.Location order by 
dae.location, dae.date) as RollingVaccinated
From PortfolioProject..['covid deaths$'] dae
Join PortfolioProject..['Covid vaccinations$'] vac
	on dae.location = vac.location
	and dae.date = vac.date 
 --where dae.continent is not null
--order by 2,3
Select *, (RollingVaccinated/Population)*100 as VaccinatedPercentage
From #PercentPopulationVaccinated


--Creating View for data visualization
Create View PercentagePopulationVaccinated as
Select dae.continent, dae.location, dae.date, dae.population,vac.new_vaccinations, 
Sum(Cast(vac.new_vaccinations as bigint)) OVER (Partition by dae.Location order by 
dae.location, dae.date) as RollingVaccinated
From PortfolioProject..['covid deaths$'] dae
Join PortfolioProject..['Covid vaccinations$'] vac
	on dae.location = vac.location
	and dae.date = vac.date 
 where dae.continent is not null
 --order by 2,3
