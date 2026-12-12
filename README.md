# Deploy-logg

## Projektbeskrivning

Deploy-loggen är en MySQL-databas med en Python-app i terminalen som håller koll på användare, projekt, miljöer, releaser och deployments, och på vilka deployments som lyckades eller misslyckades.

## Krav

- MySQL 8 (eller Docker, se nedan)
- Python 3

## Konfigurera

Skapa filen `.env` i rotmappen, bredvid `schema.sql`:

```
DB_HOST=localhost
DB_PORT=3311
DB_USER=student
DB_PASSWORD=your_password
DB_NAME=deploy_logg
```

`.env` finns i `.gitignore` och checkas aldrig in. Både appen och `compose.yaml` läser inloggningsuppgifterna härifrån.

## Starta databasen med Docker (valfritt)

Har du Docker kan du starta en färdig MySQL 8-server med samma inställningar som i `.env`:

```bash
docker compose up -d
```

Första gången containern startar kör den automatiskt `schema.sql` och `data.sql`, så databasen `deploy_logg` är klar med tabeller, vy och testdata. Då kan du hoppa över nästa steg. Stoppa servern med `docker compose down`, eller `docker compose down -v` om du även vill radera datan och börja om från början.

## Installera databasen (utan Docker)

Kör först `schema.sql`, som skapar databasen `deploy_logg`, alla tabeller och vyn `deployment_log` som appens menyval 1 använder. Kör sedan `data.sql`, som fyller tabellerna med testdata. Kör kommandona från projektets rotmapp. Byt host, port och användare om din MySQL-server har andra inställningar.

```bash
mysql -h 127.0.0.1 -P 3311 -u student -p < schema.sql
mysql -h 127.0.0.1 -P 3311 -u student -p < data.sql
```

`schema.sql` tar bort och skapar om tabellerna, så du kan köra filerna igen för att återställa testdatan.

`queries.sql` behövs inte för installationen. Den innehåller exempelfrågor att läsa och köra en i taget. Tänk på att CRUD-exemplen (INSERT, UPDATE, DELETE) ändrar testdatan.

## Köra appen

```bash
python3 -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
python app/main.py
```

Appen visar en meny. Där kan du visa deployments per status, lägga till, ändra och ta bort användare, söka användare sida för sida och visa en rapport per projekt.

## Filer

- `schema.sql`: skapar databasen, tabellerna (users, projects, project_members, environments, releases, deployments) och vyn `deployment_log`.
- `data.sql`: testdata för alla tabeller.
- `queries.sql`: exempelfrågor mot databasen (CRUD, LIKE, sidindelning, JOIN, GROUP BY och användning av vyn).
- `app/`: Python-appen (`main.py`) med menyn och de parametriserade frågorna.
- `requirements.txt`: Python-paketen som appen behöver.
- `compose.yaml`: startar MySQL 8 i Docker med inställningarna från `.env`.
- `database-diagram.png`: ER-diagram.
- `reflektion.pdf`: kort motivering av arkitektur, normalisering, säkerhet och designval.
