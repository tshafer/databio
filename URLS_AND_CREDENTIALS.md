# Databiologics - URLs and Credentials Reference

## 🌐 Application URLs

### Frontend UI Modules
| Module | URL | Purpose | Supported User Roles |
|--------|-----|---------|---------------------|
| **Impact Dashboard** | http://localhost:3000 | Impact tracking, analytics, reporting | ✅ Staff, SuperAdmin, InsightsUser<br>❌ Patient, AccessUser |
| **Super Admin** | http://localhost:3001 | Administrative interface, user management | ✅ SuperAdmin, Staff<br>❌ Patient, AccessUser, InsightsUser |
| **Patient Portal** | http://localhost:3002 | Patient-facing interface | ✅ Patient<br>❌ Staff, SuperAdmin, AccessUser, InsightsUser |
| **Access Management** | http://localhost:3003 | Access control, permissions | ✅ AccessUser, Staff, SuperAdmin<br>❌ Patient, InsightsUser |

### Backend Services
| Service | URL | Purpose | Access |
|---------|-----|---------|--------|
| **Rails API** | http://localhost:21003 | Main application API endpoints | Authenticated users |
| **Keratin AuthN (Public)** | http://localhost:21001 | Authentication endpoints | Frontend applications |
| **Keratin AuthN (Admin)** | http://localhost:21002 | Admin API for user management | Admin users only |

### Infrastructure
| Service | Connection | Purpose |
|---------|------------|---------|
| **PostgreSQL** | localhost:5432 | Application database |
| **Redis** | localhost:6379 | Caching and session storage |

---

## 🎯 Which URL Should Each User Type Use?

### 🏥 Staff Users (Provider/Medical Assistant)
**Recommended URLs:**
- **Primary**: http://localhost:3000 (Impact Dashboard) - Analytics and reporting
  - **Login**: provider1@example.com / Secret
- **Alternative**: http://localhost:3000 (Impact Dashboard) - Analytics and reporting
  - **Login**: provider2@example.com / Secret
- **Alternative**: http://localhost:3000 (Impact Dashboard) - Analytics and reporting
  - **Login**: medicalassistant@example.com / Secret

**⚠️ Note**: Staff users cannot access Super Admin (3001) or Access Management (3003)

**Sample Users**: provider1@example.com, medicalassistant@example.com

### 👑 SuperAdmin Users
**⚠️ No users currently have SuperAdmin access**

**If SuperAdmin access is needed:**
- **Primary**: http://localhost:3001 (Super Admin) - Complete system control
- **Secondary**: http://localhost:3000 (Impact Dashboard) - System analytics
- **Optional**: http://localhost:3003 (Access Management) - Advanced permissions

**Note**: SuperAdmin role must be assigned manually (see INTERFACE_ACCESS_GUIDE.md)

### 🏥 Patient Users
**Recommended URLs:**
- **Primary**: http://localhost:3002 (Patient Portal) - Patient-specific interface
  - **Login**: patient1@example.com / Secret

**Sample Users**: patient1@example.com, patient2@example.com

### 🔐 AccessUser Role
**⚠️ No users currently have AccessUser access**

**If AccessUser access is needed:**
- **Primary**: http://localhost:3003 (Access Management) - Permission management
- **Optional**: http://localhost:3001 (Super Admin) - If granted access

**Note**: AccessUser role must be assigned manually (see INTERFACE_ACCESS_GUIDE.md)

### 📊 InsightsUser Role
**Recommended URLs:**
- **Primary**: http://localhost:3000 (Impact Dashboard) - Analytics and insights
  - **Login**: provider2@example.com / Secret

**Sample Users**: Custom users with InsightsUser role

---

## 👥 User Credentials

### Application Users (For UI Login)

#### Provider Users (Staff Role)
| Email | Password | Role | Access |
|-------|----------|------|--------|
| provider1@example.com | Secret | Staff | Impact, Super Admin, Access |
| provider2@example.com | Secret | Staff | Impact, Super Admin, Access |
| provider3@example.com | Secret | Staff | Impact, Super Admin, Access |
| provider4@example.com | Secret | Staff | Impact, Super Admin, Access |

#### Medical Staff
| Email | Password | Role | Access |
|-------|----------|------|--------|
| medicalassistant@example.com | Secret | Staff | Impact, Super Admin, Access |

#### Patient Users
| Email | Password | Role | Access |
|-------|----------|------|--------|
| patient1@example.com | Secret | Patient | Patient Portal only |
| patient2@example.com | Secret | Patient | Patient Portal only |
| patient3@example.com | Secret | Patient | Patient Portal only |
| patient4@example.com | Secret | Patient | Patient Portal only |

### Auth-Only Users (API Access)
| Email | Password | Purpose |
|-------|----------|---------|
| kate@example.com | DataSecret | Development/Testing |
| dorothy@example.com | DataSecret | Development/Testing |
| mary@example.com | DataSecret | Development/Testing |
| marty@example.com | DataSecret | Development/Testing |

---

## 🔐 System Credentials

### Authentication Service
| Service | Username | Password | Purpose |
|---------|----------|----------|---------|
| **Keratin AuthN Admin** | admin | admin123 | User management via admin API |

### Database Access
| Database | Username | Password | Purpose |
|----------|----------|----------|---------|
| **Main App DB** | data_biologics_dev | dev | Application data |
| **Auth DB** | data_biologics_dev | dev | User authentication data |

### Development Tools
| Tool | Token/Key | Purpose |
|------|-----------|---------|
| **API Bypass** | dataBiologicsDEVteam | Development API access |

---

## 🎯 Quick Access Guide

### For Administrators
1. **Super Admin Interface**: http://localhost:3001
2. **Login**: provider1@example.com / Secret
3. **Admin API**: http://localhost:21002 (admin/admin123)

### For Staff/Providers
1. **Impact Dashboard**: http://localhost:3000
2. **Login**: provider2@example.com / Secret
3. **Access Management**: http://localhost:3003

### For Patients
1. **Patient Portal**: http://localhost:3002
2. **Login**: patient1@example.com / Secret

### For Developers
1. **API Endpoints**: http://localhost:21003
2. **Bypass Token**: dataBiologicsDEVteam
3. **Database**: localhost:5432 (data_biologics_dev/dev)

---

## 🚀 Getting Started

### First Time Setup
```bash
# Run initial setup
./setup.sh /path/to/databiologics-UI /path/to/databiologics-api

# This will:
# - Create all user accounts
# - Set up authentication
# - Start all services
# - Display these credentials
```

### Daily Usage
```bash
# Start all services
./start.sh

# Stop all services
./stop.sh
```

### Verify Everything is Running
```bash
# Check service status
docker-compose ps

# Test UI modules
curl -I http://localhost:3000  # Impact
curl -I http://localhost:3001  # Super Admin
curl -I http://localhost:3002  # Patient
curl -I http://localhost:3003  # Access

# Test backend
curl -I http://localhost:21003 # Rails API
curl -I http://localhost:21001 # Auth service
```

---

## 🔧 Troubleshooting

### Can't Access UI Modules
1. Check if containers are running: `docker-compose ps`
2. Check logs: `docker-compose logs dbio-super-admin`
3. Verify ports aren't blocked

### Login Issues
1. Verify user has correct role assigned
2. Check Keratin AuthN logs: `docker-compose logs keratin_auth`
3. Ensure user exists in both databases

### API Access Issues
1. Check backend logs: `docker-compose logs backend`
2. Verify CORS configuration
3. Test with bypass token: dataBiologicsDEVteam

### Database Issues
1. Check database logs: `docker-compose logs db`
2. Verify migrations ran: Check setup logs
3. Connect to database: `docker-compose exec db psql -U data_biologics_dev -d dbio_primary_dev`
