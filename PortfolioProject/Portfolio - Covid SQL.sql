SELECT *
FROM CovidDeaths
WHERE continent is not null
ORDER BY 3,4

--SELECT *
--FROM CovidVaccinations
--ORDER BY 3,4

SELECT Location, Date, total_cases, new_cases, total_deaths, population
FROM CovidDeaths
ORDER BY 1,2

 -- LOOKING AT TOTAL CASES VS TOTAL DEATHS 
 -- Shows likelyhood of dying if you contract covid 
SELECT 
    Location, 
    Date, 
    total_cases, 
    total_deaths, 
    (CAST(total_deaths AS FLOAT) / NULLIF(total_cases, 0)) * 100 AS DeathPercentage
FROM CovidDeaths
WHERE Location like '%states%'
ORDER BY 1, 2;

-- LOOKING AT TOTAL CASES VS POPULATION
-- shows us what percentage of the population has died of covid
SELECT Location, Date, total_cases, population ,(CAST(total_cases AS FLOAT)/population) * 100 AS PercentPopulationInfected
FROM CovidDeaths
WHERE Location like '%states%'
ORDER BY 1, 2;

-- COUNTRIES WITH HIGHEST INFECTION RATE COMPARED TO POPULATION
SELECT Location,max(total_cases) as HighestInfectionCount, population ,(MAX(CAST(total_cases AS FLOAT)/population)) * 100 AS PercentPopulationInfected
FROM CovidDeaths
--WHERE Location like '%states%'
GROUP BY Population, Location
ORDER BY PercentPopulationInfected DESC


-- COUNTRIES WITH THE HIGHEST DEATH COUNT PER POP
SELECT Location, MAX(total_deaths) as TotalDeathCount
FROM CovidDeaths
WHERE continent is not null
--WHERE Location like '%states%'
GROUP BY  Location
ORDER BY TotalDeathCount DESC

-- BREAKDOWN BY CONTINENT
SELECT Location, MAX(total_deaths) as TotalDeathCount
FROM CovidDeaths
WHERE continent is null
--WHERE Location like '%states%'
GROUP BY  Location
ORDER BY TotalDeathCount DESC

-- SHOWING CONTINENTS WITH HIGHEST DEATH COUNT
SELECT continent, MAX(total_deaths) as TotalDeathCount
FROM CovidDeaths
WHERE continent is not null
--WHERE Location like '%states%'
GROUP BY  continent
ORDER BY TotalDeathCount DESC

-- GLOBAL NUMBERS

-- Global Death Percentage 
SELECT SUM(new_cases) as total_cases, sum(new_deaths) as total_deaths, SUM(cast(New_Deaths as FLOAT))/sum(new_cases) * 100 as DeathPercentage
FROM CovidDeaths
--WHERE Location like '%states%' 
WHERE continent is not null
--GROUP BY date
ORDER BY 1, 2;

-- Looking at Total Population vs Vaccinations 
-- Rolling Count 
SELECT dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations, sum(vac.new_vaccinations) OVER (Partition By dea.location order by dea.location, dea.date) as RollingVacCount
FROM CovidDeaths dea
join CovidVaccinations vac
    on dea.location = vac.location and dea.date = vac.date
WHERE dea.continent is not null
ORDER BY 2 ,3


-- USE CTE 
WITH PopvsVac (Continent, Location, Date, Population,New_Vaccinations, RollingVacCount)
as
(
SELECT dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations, sum(vac.new_vaccinations) OVER (Partition By dea.location order by dea.location, dea.date) as RollingVacCount
FROM CovidDeaths dea
join CovidVaccinations vac
    on dea.location = vac.location and dea.date = vac.date
WHERE dea.continent is not null
)
Select * , (cast(RollingVacCount as float)/Population)*100
From PopvsVac

-- Using a Temp Table 
DROP TABLE IF exists #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_Vaccinations numeric,
RollingVacCount numeric
)

Insert into #PercentPopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations, sum(vac.new_vaccinations) OVER (Partition By dea.location order by dea.location, dea.date) as RollingVacCount
FROM CovidDeaths dea
join CovidVaccinations vac
    on dea.location = vac.location and dea.date = vac.date
WHERE dea.continent is not null

Select * , (cast(RollingVacCount as float)/Population)*100
From #PercentPopulationVaccinated

-- Creating View to Store Data for Later

Create View PercentPopulationVaccinated as 
SELECT dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations, sum(vac.new_vaccinations) OVER (Partition By dea.location order by dea.location, dea.date) as RollingVacCount
FROM CovidDeaths dea
join CovidVaccinations vac
    on dea.location = vac.location and dea.date = vac.date
WHERE dea.continent is not null
--ORDER BY 2 ,3

