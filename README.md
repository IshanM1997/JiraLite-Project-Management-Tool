# 📋 JiraLite — Project Management Tool

A full-stack **Jira-inspired** project management app built with **Django REST Framework** and **Angular 17 + Angular Material**. Covers workspaces, boards, Kanban columns, tickets with drag-and-drop, comments, file attachments, and role-based permissions.

---

## ✨ Feature Overview

| Feature | Details |
|---|---|
| **Workspaces** | Multi-workspace support; each with members, roles (Owner / Admin / Member / Viewer) |
| **Boards** | Multiple boards per workspace; each auto-creates 4 default columns |
| **Kanban Columns** | Draggable columns; custom name/colour; done-column flag |
| **Tickets** | Types (Task, Bug, Story, Epic, Subtask), priorities, labels, assignees (M2M), story points, due dates, parent–child hierarchy |
| **Drag & Drop** | CDK DragDrop — reorder tickets within a column and move across columns; bulk-reorder API call |
| **Comments** | Threaded comments on tickets; author-only edit/delete; "edited" badge |
| **File Attachments** | Upload up to 10 MB per file; category icons; uploader/admin delete |
| **Permissions** | Owner > Admin > Member > Viewer — enforced on every write endpoint |
| **Nested Serializers** | DRF nested serializers: Board→Columns, Ticket→Assignees→Labels→Subtasks |
| **Search & Filter** | Filter board by keyword, priority, and type |
| **Admin Panel** | Full Django admin for all models |
| **Seed Data** | 4 demo users, 2 workspaces, 3 boards, 12 tickets with comments and labels |

---

## 🏗 Folder Structure

```
jiralite/
├── run.sh                          ← One-command setup & launch
├── README.md
├── .gitignore
│
├── backend/                        ← Django 4.2 project
│   ├── manage.py
│   ├── requirements.txt
│   ├── .env.example
│   ├── media/                      ← Uploaded file storage
│   │
│   ├── jiralite/                   ← Django project package
│   │   ├── settings.py             ← JWT, CORS, DRF, file upload config
│   │   ├── urls.py                 ← Root URL router
│   │   └── wsgi.py
│   │
│   ├── users/                      ← Custom AbstractBaseUser
│   │   ├── models.py               ← User (UUID PK, avatar_color, avatar_initials)
│   │   ├── serializers.py          ← UserMiniSerializer (nested), RegisterSerializer
│   │   ├── views.py                ← register, login, profile, user search
│   │   └── urls.py
│   │
│   ├── workspaces/                 ← Workspace + member management
│   │   ├── models.py               ← Workspace, WorkspaceMember (role choices)
│   │   ├── serializers.py          ← Nested members inside WorkspaceDetailSerializer
│   │   ├── permissions.py          ← IsWorkspaceMember, IsWorkspaceAdminOrOwner, IsWorkspaceOwner
│   │   ├── views.py                ← CRUD + invite/update/remove members
│   │   └── urls.py
│   │
│   ├── boards/                     ← Board + Column
│   │   ├── models.py               ← Board, Column (order, is_done_column)
│   │   ├── serializers.py          ← Nested columns; auto-create 4 default columns
│   │   ├── views.py                ← CRUD + column reorder endpoint
│   │   └── urls.py
│   │
│   ├── tickets/                    ← Core ticket entity
│   │   ├── models.py               ← Ticket (M2M assignees, labels, parent FK, type, priority)
│   │   ├── serializers.py          ← TicketListSerializer, TicketDetailSerializer (nested subtasks)
│   │   │                             TicketCreateSerializer (handles M2M assignee_ids / label_ids)
│   │   ├── views.py                ← CRUD, move, bulk-reorder, label CRUD
│   │   └── urls.py
│   │
│   ├── comments/                   ← Ticket comments
│   │   ├── models.py               ← Comment (author FK, edited flag)
│   │   ├── views.py                ← list/create + author-only update/delete
│   │   └── urls.py
│   │
│   ├── attachments/                ← File attachments
│   │   ├── models.py               ← Attachment (file, mime_type, file_size, upload_path)
│   │   ├── views.py                ← multipart upload, size check, permission-guarded delete
│   │   └── urls.py
│   │
│   └── core/                       ← Shared / seed
│       ├── admin.py                ← Registers ALL models in Django admin
│       └── management/commands/
│           └── seed_data.py        ← Seeds users, workspaces, boards, tickets, comments
│
└── frontend/                       ← Angular 17 standalone app
    ├── angular.json
    ├── package.json
    ├── proxy.conf.json             ← /api/* + /media/* → http://localhost:8000
    ├── tsconfig.json
    ├── tsconfig.app.json
    │
    └── src/
        ├── index.html
        ├── main.ts
        ├── styles.scss             ← Material indigo theme, design tokens, CDK drag styles
        │
        └── app/
            ├── app.component.ts   ← Root shell (router-outlet)
            ├── app.config.ts      ← provideRouter + provideHttpClient + authInterceptor
            ├── app.routes.ts      ← Lazy routes; authGuard / guestGuard
            │
            ├── core/
            │   ├── guards/
            │   │   └── guards.ts              ← authGuard, guestGuard, authInterceptor (all-in-one)
            │   └── services/
            │       ├── auth.service.ts        ← JWT login/register, Signal<User>
            │       ├── workspace.service.ts   ← Workspace + member API calls
            │       └── api.service.ts         ← BoardService, TicketService,
            │                                     CommentService, AttachmentService
            │
            ├── shared/
            │   └── models/
            │       └── models.ts              ← All TS interfaces + PRIORITY_META, TYPE_META, ROLE_META
            │
            └── features/
                ├── auth/
                │   ├── login/login.component.ts      ← Reactive form + demo fill
                │   └── signup/signup.component.ts    ← Register
                │
                ├── shell/
                │   └── shell.component.ts            ← Sidenav layout wrapping all auth pages
                │                                        (workspace list in sidebar, user menu)
                │
                ├── dashboard/
                │   └── dashboard.component.ts        ← Stats overview + workspace grid
                │
                ├── workspace/
                │   └── workspace.component.ts        ← Boards tab + Members tab + Settings tab
                │                                        (invite, role change, remove member)
                │
                ├── board/
                │   └── board.component.ts            ← Full Kanban board with CDK DragDrop
                │                                        across columns, filter bar, column CRUD
                │
                └── ticket/
                    └── ticket-dialog.component.ts    ← Full-screen dialog:
                                                         form fields, status/type/priority/assignees,
                                                         labels, comments tab, attachments tab,
                                                         drag-and-drop file upload
```

---

## 🚀 Quick Start

### Option A — One command (recommended)

```bash
unzip jiralite.zip
cd jiralite
chmod +x run.sh
./run.sh setup      # installs everything + seeds DB
./run.sh start      # starts both servers
```

Then open **http://localhost:4200**

### Option B — Manual

```bash
# ── Backend ──────────────────────────────────────────
cd jiralite/backend
python3 -m venv venv
source venv/bin/activate          # Windows: venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate
python manage.py seed_data
python manage.py runserver         # → http://localhost:8000

# ── Frontend (new terminal) ───────────────────────────
cd jiralite/frontend
npm install --legacy-peer-deps
npx ng serve --proxy-config proxy.conf.json
# → http://localhost:4200
```

### Demo accounts

| Email | Password | Role |
|---|---|---|
| demo@jiralite.com  | demo1234  | Owner  |
| alice@jiralite.com | alice1234 | Admin  |
| bob@jiralite.com   | bob1234   | Member |
| carol@jiralite.com | carol1234 | Member |

---

## 📡 API Reference

### Auth
| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/auth/register/` | Register + returns JWT |
| POST | `/api/auth/login/` | Login + returns JWT |
| GET/PUT | `/api/auth/me/` | View / update profile |
| GET | `/api/auth/search/?q=alice` | Search users for assignee picker |

### Workspaces
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/api/workspaces/` | List / create |
| GET/PUT/DELETE | `/api/workspaces/<id>/` | Detail / update / delete (owner only) |
| GET/POST | `/api/workspaces/<id>/members/` | List members / invite |
| PUT/DELETE | `/api/workspaces/<id>/members/<mid>/` | Update role / remove |

### Boards & Columns
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/api/boards/workspace/<wsId>/` | List / create boards |
| GET/PUT/DELETE | `/api/boards/workspace/<wsId>/<id>/` | Board detail |
| GET/POST | `/api/boards/workspace/<wsId>/<bId>/columns/` | List / create columns |
| PUT/DELETE | `/api/boards/workspace/<wsId>/<bId>/columns/<cId>/` | Update / delete column |
| POST | `/api/boards/workspace/<wsId>/<bId>/columns/reorder/` | Drag reorder columns |

### Tickets
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/api/tickets/workspace/<wsId>/board/<bId>/` | List (filterable) / create |
| GET/PATCH/DELETE | `/api/tickets/workspace/<wsId>/board/<bId>/<id>/` | Detail / update / delete |
| POST | `/api/tickets/workspace/<wsId>/board/<bId>/<id>/move/` | Move to column |
| POST | `/api/tickets/workspace/<wsId>/board/<bId>/bulk-reorder/` | CDK drop reorder |
| GET/POST | `/api/tickets/workspace/<wsId>/board/<bId>/labels/` | List / create labels |
| DELETE | `/api/tickets/workspace/<wsId>/board/<bId>/labels/<lId>/` | Delete label |

### Comments
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/api/comments/workspace/<wsId>/board/<bId>/ticket/<tId>/` | List / create |
| PUT/DELETE | `/api/comments/workspace/<wsId>/board/<bId>/ticket/<tId>/<cId>/` | Edit (author only) / delete |

### Attachments
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/api/attachments/workspace/<wsId>/board/<bId>/ticket/<tId>/` | List / upload (multipart) |
| DELETE | `/api/attachments/workspace/<wsId>/board/<bId>/ticket/<tId>/<aId>/` | Delete (uploader or admin) |

---

## 🧠 Key Architecture Concepts

### Nested DRF Serializers
`TicketDetailSerializer` embeds `subtasks` (list of `TicketListSerializer`), `assignees` (list of `UserMiniSerializer`), `labels` (list of `LabelSerializer`), and `column_info` (`ColumnSerializer`) — all read-only nested fields. Write operations use flat `assignee_ids` / `label_ids` lists resolved in `create()` / `update()`.

### CDK Drag-and-Drop
`CdkDropList` per column with `[cdkDropListConnectedTo]="columnIds()"` links all columns. On drop, `transferArrayItem` updates local state instantly, then a single `bulk-reorder` POST persists the new `{id, column_id, order}` for every affected ticket.

### Permission System
`WorkspaceMember.role` drives everything:
- `viewer` — read only
- `member` — create/edit tickets and comments they own
- `admin` — invite members, manage boards and columns
- `owner` — all admin rights + delete workspace

Enforced by checking `ws.members.filter(user=request.user).first().role` on every mutating view.

### M2M Relationships
- `Ticket ↔ User` (assignees) — resolved via `assignee_ids` on write
- `Ticket ↔ Label` (labels) — resolved via `label_ids` on write
- `Label` is scoped to a board (unique_together `name + board`)

---

## 🎨 Design Tokens

| Token | Value | Usage |
|---|---|---|
| `--primary` | `#3949AB` | Indigo — buttons, active states |
| `--primary-light` | `#E8EAF6` | Backgrounds, chips |
| `--accent` | `#00838F` | Teal accent |
| `--sidebar-bg` | `#0D1117` | Dark sidebar (GitHub-style) |
| `--bg` | `#F4F5F7` | Page background (Jira-style) |
| `--critical` | `#E53935` | Critical priority |
| `--high` | `#FB8C00` | High priority |
| Font display | Plus Jakarta Sans | Headings |
| Font body | Inter | All UI text |

---

## 🔧 Production Checklist

- [ ] Set `SECRET_KEY` from environment variable
- [ ] Set `DEBUG=False`
- [ ] Replace SQLite with PostgreSQL
- [ ] `python manage.py collectstatic`
- [ ] Serve with gunicorn + nginx
- [ ] Store `MEDIA_ROOT` on S3 or persistent volume
- [ ] Build Angular: `npm run build` → serve `dist/` from nginx
- [ ] Update `CORS_ALLOWED_ORIGINS` to production domain
