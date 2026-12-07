# Hapag-Hanap

**Tell it what's in your fridge — get authentic Filipino recipes you can cook right now.**

Hapag-Hanap is a recipe-finder web app for Filipino home cooking. Instead of searching by dish name, you pick the ingredients you already have, and the app suggests dishes that use them. It helps home cooks find inspiration, cut down on food waste, and decide quickly what to make with what they have.

It was built as a course project for **ITE 308**, using PHP and MySQL.

<!-- 🌐 Live demo: add your hosted link here if the app is deployed. -->

---

## Table of contents

1. [Who is this for?](#who-is-this-for)
2. [Take a tour of the app](#take-a-tour-of-the-app)
3. [How it works](#how-it-works)
4. [Run it yourself](#run-it-yourself)
5. [Project structure](#project-structure)
6. [Known limitations](#known-limitations)
7. [Credits](#credits)

---

## Who is this for?

| If you are a… | You can… |
| :-- | :-- |
| **Home cook** | Choose the ingredients you have and instantly see what Filipino dishes you can make. |
| **Someone short on time** | Browse the full recipe list, with prep time, cook time, and servings at a glance. |
| **Student or developer** | Read a small, complete PHP + MySQL project with sessions, password hashing, file uploads, and JSON/AJAX endpoints. |

---

## Take a tour of the app

### 1. Log in or register

Create an account with an email, username, and password (at least 8 characters), or sign in to an existing one. Passwords are stored hashed, never as plain text.

![Login](docs/screenshots/login.png)

![Register](docs/screenshots/register.png)


### 2. Home — find recipes by ingredient

The home page lists every ingredient as a searchable checklist (**Available Ingredients**), and the ones you tick appear in a **Selected Ingredients** panel. Choose **at least three**, press **What can I cook?**, and the app returns the **top 10 recipes** that use the most of them, ranked by how many of your ingredients each recipe contains, with category tags on each result.

![Home](docs/screenshots/home.png)

### 3. Recipe list

Browse every recipe in the database, alphabetically, with its tags, prep time, cook time, and servings.

![Recipe List](docs/screenshots/recipe-list.png)

### 4. Recipe details

Open a recipe to see its description, background articles, ingredients, step-by-step instructions, nutrition information, categories, and special tags (for example "Celebration"). Tap the star to save it as a **favorite** (login required).

![Recipe Details](docs/screenshots/recipe-details.png)

### 5. Profile and favorites

Your profile shows your username, description, profile picture, and your saved favorite recipes. Click the pencil icon on your picture to change your username and description or upload a new profile picture.

![Profile](docs/screenshots/profile.png)

---

## How it works

```text
Browser ──► PHP pages (home.php, recipes/…, profile/…)
              │
              ├─ sessions for login state
              ├─ utils/queries.php   ingredient matching, favorites
              └─ MySQL / MariaDB     database "hapaghanap"
```

**Finding recipes:** when you press **What can I cook?**, `js/home.js` posts them as JSON to `home.php`. The server counts, for each recipe, how many of the chosen ingredients it uses, keeps recipes that match the minimum (3), and returns the best 10 as JSON.

**The recipe data** lives in `utils/` as JSON files:

| File | Contents |
| :-- | :-- |
| `foodsDB.json` | 92 Filipino recipes: description, ingredients, instructions, nutrition, tags, and a link to the original author |
| `ingredients.json` | 156 ingredients, each with an image |
| `foodCategories.json` | 27 dish categories (Appetizer, Soup, Dessert, …) |

### The database

The app uses a MySQL/MariaDB database named **`hapaghanap`**. Everything needed to create and fill it is in `database/`:

| File | Purpose |
| :-- | :-- |
| `database/schema.sql` | Creates all tables |
| `database/seed.sql` | Loads the 92 recipes (with ingredients, instructions, nutrition, tags, and categories), 159 ingredients, 27 food categories, and one demo user |
| `utils/build_seed_sql.php` | Rebuilds `seed.sql` from the JSON files in `utils/` (`php utils/build_seed_sql.php > database/seed.sql`) |

| Table | Used for |
| :-- | :-- |
| `users` | Accounts: email, hashed password, username, profile picture, description |
| `recipes` | One row per recipe: name, Tagalog name, description, author, link to the original, image, video |
| `recipe_details` | Prep, cook, and total time (minutes), servings, calories |
| `ingredients`, `recipe_ingredients` | The ingredient list, and which ingredients (with amounts) each recipe uses |
| `recipe_instructions` | Numbered cooking steps |
| `recipe_nutrition`, `recipe_information` | Nutrition facts, and background articles shown on the recipe page |
| `recipe_tags`, `recipe_special_tags` | Dish types (used by the tag filter) and occasion tags such as "Celebration" |
| `food_categories`, `recipe_categories` | Dish categories and their links to recipes |
| `user_favorites` | Which recipes each user has starred |

> The original repository did not include a schema, so `schema.sql` was reconstructed from the SQL used throughout the PHP code. It has been tested end to end (registration, login, ingredient search, recipe pages, favorites, and profile uploads) on MariaDB.

---

## Run it yourself

| Option | Best for |
| :-- | :-- |
| [A. Docker Compose](#option-a--docker-compose-recommended) | The quickest start — database, recipes, and web server in one command |
| [B. PHP and MariaDB on your machine](#option-b--php-and-mariadb-without-docker) | Development with XAMPP, MAMP, or Laragon |

### Option A — Docker Compose (recommended)

**Requirements:** Docker and Docker Compose.

```bash
git clone <repository-url>
cd Hapag-Hanap
docker compose up --build -d
```

The first start creates the database and loads all the recipes automatically (give it a few seconds). Then open:

| Service | URL | Notes |
| :-- | :-- | :-- |
| **Hapag-Hanap** | <http://localhost:8090> | Sign in with the demo account below, or register your own |
| Adminer (database viewer) | <http://localhost:8091> | Server `db` · user `hapag` · password `hapagpass` · database `hapaghanap` |

**Demo account:** `user1@gmail.com` / `password123`

Useful commands:

```bash
docker compose logs -f web      # watch the web server log
docker compose down             # stop (your data is kept)
docker compose down -v          # stop and delete the database and uploaded pictures
```

- The database scripts run **only the first time** the database starts. After changing `database/*.sql`, run `docker compose down -v` and start again.
- Uploaded profile pictures and the database live in Docker volumes, so they survive restarts.
- Change the ports or the database password with environment variables: `WEB_PORT`, `ADMINER_PORT`, `DB_PASSWORD`, `DB_ROOT_PASSWORD`.
- For live editing while you develop, add `- .:/var/www/html` under the `web` service's `volumes` in `docker-compose.yml`.

> 🔒 Before putting the app on the internet, change `DB_PASSWORD` and `DB_ROOT_PASSWORD`, remove the demo user (`DELETE FROM users WHERE email = 'user1@gmail.com';`), and don't publish the Adminer port.

### Option B — PHP and MariaDB without Docker

**Requirements:** PHP 8+ with `pdo_mysql` and `mysqli`, and **MariaDB** (or MySQL).

1. **Create and fill the database**

   ```bash
   mysql -u root -p < database/schema.sql
   mysql -u root -p hapaghanap < database/seed.sql
   ```

2. **Set the connection** (only if yours differs from the defaults: host `localhost`, user `root`, empty password, database `hapaghanap`). Either edit `dbconnect.php` or set the environment variables `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, and `DB_PASSWORD`.

3. **Make `images/uploads/` writable** by your web server (profile pictures are saved there).

4. **Start the app from the project folder**, so that it is served at the root of the site:

   ```bash
   php -S localhost:8000
   # open http://localhost:8000/
   ```

   With XAMPP/MAMP, point a virtual host's document root at the project folder. The app expects to live at the root of its address, not in a sub-folder such as `/Hapag-Hanap/`.

> The queries were written for and tested with MariaDB. On MySQL 8 the recipe list may fail with a `ONLY_FULL_GROUP_BY` error unless you remove that mode from `sql_mode`.

---

## Project structure

```text
.
├── index.php            # Login page
├── register.php         # Registration page
├── user-account.php     # Handles register and login form submissions
├── logout.php
├── home.php             # Ingredient picker + recipe search endpoint
├── dbconnect.php        # Database connection (reads DB_* environment variables)
├── recipes/             # recipe-list.php, selected-recipe.php, toggle-favorite.php
├── profile/             # profile, edit-profile, followers, following, submitted
├── js/                  # home.js, toggleFavorite.js, togglePasswordVisibility.js
├── css/                 # Page stylesheets (sidebar.css = the shared navigation bar) and background image
├── includes/            # sidebar.php - the navigation bar shared by every page
├── assets/images/       # Ingredient and category icons
├── images/uploads/      # User-uploaded profile pictures
├── database/            # schema.sql and seed.sql (loaded automatically by Docker)
├── utils/               # queries.php, recipe/ingredient JSON data, build_seed_sql.php
├── Dockerfile           # PHP 8.2 + Apache image
├── docker-compose.yml   # Web app + MariaDB + Adminer
└── docker/php.ini       # Upload limits and error settings for the container
```

---

## Known limitations

- **Followers, Following, and Submitted Recipes are UI mockups.** Those pages show fixed sample content and are not connected to the database yet. The "Edit profile" page (`edit-profile.php`) is also a mockup; real profile editing happens on the Profile page.
- **Served from the site root.** Image paths such as `/assets/images/...` assume the app is not inside a sub-folder.
- **Folder names are case-sensitive on Linux and in Docker.** All folders are lowercase (`css/`, `profile/`, `recipes/`) and every link in the code matches them exactly (for example `css/register.css`). Keep that capitalization when you add pages or links, or the styles and pages will fail to load in Docker even though they work on Windows.
- **One image is missing** from the repository (`friedtilapia.png`, used only on the mockup Submitted Recipes page).
- **Demo account and default passwords** are for local use only. See the security note in the Docker section.

---

## Credits

- Recipe data is adapted from the open-source [Authentic Pinoy Recipes App](https://github.com/godkingjay/Authentic-Pinoy-Recipes-App) (MIT License). Each recipe links back to its original author.
- Login and registration flow was guided by a YouTube tutorial credited in `index.php`.
- Icons by Font Awesome.
