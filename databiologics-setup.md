# 🚀 DataBiologics API -- Local Setup Guide

This guide walks you through installing dependencies, setting up the
database, and running backend services for the **databiologics-api**
project.

------------------------------------------------------------------------

## 1️⃣ Install Gems in the Root Folder

``` bash
cd DataBiologics/databiologics-api
bundle install
```

------------------------------------------------------------------------

## 2️⃣ Move into the Applications Folder

``` bash
cd applications/data_biologics
```

------------------------------------------------------------------------

## 3️⃣ Install Gems Again (Inside `applications/data_biologics`)

``` bash
bundle install
```

------------------------------------------------------------------------

## 4️⃣ Install Foreman (Outside the Gemfile)

``` bash
gem install foreman
```

------------------------------------------------------------------------

## 5️⃣ Ensure PostgreSQL Has the Correct Role

``` bash
psql -U postgres -c "CREATE ROLE postgres WITH LOGIN;"
```

------------------------------------------------------------------------

## 6️⃣ Set Up the Database

``` bash
rake db:full:setup
```

------------------------------------------------------------------------

## 7️⃣ Run Backend Services (API, Auth, Sidekiq)

``` bash
foreman start
```

------------------------------------------------------------------------

## 8️⃣ Verify Containers Are Running

``` bash
docker ps | grep data_biologics_keratin_auth_1
docker ps | grep data_biologics_redis_1
```

------------------------------------------------------------------------

## 9️⃣ Fix Forking Errors on Apple Silicon (if needed)

``` bash
export OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES
export DISABLE_SPRING=true
```

------------------------------------------------------------------------

## 🔟 Run the Auth DB Setup

1.  Ensure `AUTHN_URL` in\
    `applications/databiologics/lib/tasks/auth.rake`\
    starts with **`http://`** (there are 2 locations).

2.  Run:

    ``` bash
    rake auth:db:setup
    ```

3.  After running, **remove `totp_secret`** column from the `accounts`
    table.\

4.  Then remove `"http://"` from the same `AUTHN_URL` lines in
    `auth.rake`.

------------------------------------------------------------------------

## 1️⃣1️⃣ Create Test Users

``` bash
rake auth:seed
```

------------------------------------------------------------------------

## 1️⃣2️⃣ Create Test Data Manually in PostgreSQL

-   Insert a new organization into the `organization` table.\
-   Insert a site for that organization into the `sites` table.\
-   Insert a staff user with type **Provider** into the `staffs` table.\
-   Create a relation in the `site_staffs` table.

------------------------------------------------------------------------

## 1️⃣3️⃣ Load Seed Data

``` bash
rake seeds:all
rake seeds:superadmin
rake seeds:access_user
```

------------------------------------------------------------------------

## 🩹 Fixing a Broken Database

``` bash
rake db:full:reset
```

Then repeat **steps 10--13**.

------------------------------------------------------------------------

## 🛠 Troubleshooting

-   To debug environment variables in **Procfile**, change line 2 to:

    ``` bash
    auth: env && bundle exec rake auth:docker:up
    ```

-   To reset the Auth database:

    ``` bash
    psql -U postgres
    ALTER ROLE data_bio_auth_dev WITH PASSWORD 'dev';
    ```
