# Coding Standards untuk AI Vibe Coding

> **Status:** WAJIB - Semua AI agent HARUS mengikuti standar ini
> **Purpose:** Memastikan AI menghasilkan kode yang clean, maintainable, dan profesional

---

## 1. File Size Limits

### Batas Maksimal Baris per File

| Jenis File | Maksimal Baris | Rekomendasi |
|------------|----------------|-------------|
| Controller | 1000 baris | 500 baris |
| Service/Business Logic | 800 baris | 400 baris |
| Model/Entity | 300 baris | 150 baris |
| Repository | 500 baris | 300 baris |
| Helper/Utility | 400 baris | 200 baris |
| Test File | 800 baris | 500 baris |
| Route File | 200 baris | 100 baris |
| View/Page Component | 500 baris | 300 baris |
| Partial/Component | 300 baris | 150 baris |

**Catatan Penting:**
- Batas di atas adalah **maksimal absolut**. Jika file mendekati batas, pertimbangkan refactor.
- **Separation of Concerns lebih penting dari line count**. Controller 800 baris dengan logic yang terstruktur lebih baik dari controller 200 baris yang campur aduk.
- Untuk project kompleks (multi-tenant, many roles, complex workflows), controller bisa lebih panjang selama tetap maintainable.
- Jika controller >1000 baris, **WAJIB** extract ke Service layer dan pertimbangkan split controller.
- Route file >200 baris **WAJIB** dipecah ke partials per module/sub-module.
- View/Page >500 baris **WAJIB** dipecah ke partials/components.

### Jika File Melebihi Batas

**WAJIB refactor dengan strategi berikut:**

1. **Extract ke Service Layer** - Pindahkan business logic ke Service class
2. **Extract ke Repository** - Pindahkan database queries ke Repository class
3. **Split Controller** - Bagi controller berdasarkan resource/domain
4. **Extract Helper Methods** - Pindahkan utility functions ke Helper class

**Contoh Refactoring:**

```php
// BEFORE: Controller 3000+ baris
class EmployeeController extends Controller {
    public function store(Request $request) {
        // 200 baris validation
        // 300 baris business logic
        // 100 baris database operations
        // 150 baris file handling
        // 100 baris notifications
    }
}

// AFTER: Clean architecture
class EmployeeController extends Controller {
    public function __construct(
        private EmployeeService $employeeService
    ) {}
    
    public function store(StoreEmployeeRequest $request) {
        $employee = $this->employeeService->createEmployee($request->validated());
        return redirect()->route('employees.show', $employee);
    }
}

class EmployeeService {
    public function __construct(
        private EmployeeRepository $repository,
        private EmployeeValidator $validator,
        private NotificationService $notification
    ) {}
    
    public function createEmployee(array $data): Employee {
        $this->validator->validate($data);
        $employee = $this->repository->create($data);
        $this->notification->sendWelcomeEmail($employee);
        return $employee;
    }
}
```

---

## 2. Route Organization (WAJIB)

### Prinsip Dasar

- **1 route file = 1 module/domain** (maksimal 200 baris)
- Routes **WAJIB** dikelompokkan berdasarkan module bisnis, bukan berdasarkan HTTP method
- Gunakan route groups untuk prefix, middleware, dan namespace yang sama
- Jika route file mendekati 200 baris, **WAJIB** split ke partials

### Laravel (Monolith)

```
routes/
├── web.php                          (140 baris - core routes only)
├── api.php                          (50 baris - API routes only)
├── hris_web.php                     (200 baris - HRIS module)
│   ├── require routes/partials/hris/employee.php
│   ├── require routes/partials/hris/attendance.php
│   └── require routes/partials/hris/payroll.php
├── asset_web.php                    (200 baris - Asset module)
│   ├── require routes/partials/asset/inventory.php
│   ├── require routes/partials/asset/maintenance.php
│   └── require routes/partials/asset/procurement.php
└── partials/
    ├── hris/
    │   ├── employee.php             (80 baris - Employee CRUD)
    │   ├── attendance.php           (60 baris - Attendance routes)
    │   └── payroll.php              (60 baris - Payroll routes)
    └── asset/
        ├── inventory.php            (70 baris)
        ├── maintenance.php          (65 baris)
        └── procurement.php          (65 baris)
```

**Contoh hris_web.php:**
```php
<?php

use App\Http\Controllers\hris\employee\HrisEmployeeController;

Route::middleware(['auth', 'verified'])->prefix('hris')->name('hris.')->group(function () {
    // Employee routes
    require base_path('routes/partials/hris/employee.php');
    
    // Attendance routes
    require base_path('routes/partials/hris/attendance.php');
    
    // Payroll routes
    require base_path('routes/partials/hris/payroll.php');
});
```

**Contoh partials/hris/employee.php:**
```php
<?php

use App\Http\Controllers\hris\employee\HrisEmployeeController;
use App\Http\Controllers\hris\employee\HrisEmployeeAttachmentController;

Route::prefix('employee')->name('employee.')->group(function () {
    Route::get('/', [HrisEmployeeController::class, 'index'])->name('index');
    Route::get('/create', [HrisEmployeeController::class, 'create'])->name('create');
    Route::post('/', [HrisEmployeeController::class, 'store'])->name('store');
    Route::get('/{id}', [HrisEmployeeController::class, 'show'])->name('show');
    Route::get('/{id}/edit', [HrisEmployeeController::class, 'edit'])->name('edit');
    Route::put('/{id}', [HrisEmployeeController::class, 'update'])->name('update');
    Route::delete('/{id}', [HrisEmployeeController::class, 'destroy'])->name('destroy');
    
    // Attachments
    Route::post('/{id}/attachments', [HrisEmployeeAttachmentController::class, 'store'])->name('attachments.store');
    Route::delete('/attachments/{attachment}', [HrisEmployeeAttachmentController::class, 'destroy'])->name('attachments.destroy');
});
```

### Express.js / Node.js (Fullstack Backend)

```
routes/
├── index.js                         (50 baris - router aggregator)
├── hris/
│   ├── index.js                     (30 baris - HRIS router)
│   ├── employee.js                  (80 baris - Employee routes)
│   ├── attendance.js                (60 baris)
│   └── payroll.js                   (60 baris)
└── asset/
    ├── index.js                     (30 baris)
    ├── inventory.js                 (70 baris)
    └── maintenance.js               (65 baris)
```

**Contoh routes/index.js:**
```javascript
const express = require('express');
const router = express.Router();

router.use('/hris', require('./hris'));
router.use('/asset', require('./asset'));
router.use('/document', require('./document'));

module.exports = router;
```

**Contoh routes/hris/employee.js:**
```javascript
const express = require('express');
const router = express.Router();
const employeeController = require('../../controllers/hris/employeeController');
const { authenticate, authorize } = require('../../middleware/auth');

router.use(authenticate);

router.get('/', employeeController.index);
router.post('/', authorize('hris.employee.create'), employeeController.store);
router.get('/:id', employeeController.show);
router.put('/:id', authorize('hris.employee.update'), employeeController.update);
router.delete('/:id', authorize('hris.employee.delete'), employeeController.destroy);

module.exports = router;
```

### Go (Fiber/Gin)

```
routes/
├── routes.go                        (50 baris - main router setup)
├── hris.go                          (30 baris - HRIS group)
├── hris_employee.go                 (80 baris)
├── hris_attendance.go               (60 baris)
└── asset_inventory.go               (70 baris)
```

**Contoh routes/routes.go:**
```go
package routes

func SetupRoutes(app *fiber.App) {
    api := app.Group("/api", middleware.Auth)
    
    SetupHRISRoutes(api)
    SetupAssetRoutes(api)
    SetupDocumentRoutes(api)
}
```

**Contoh routes/hris_employee.go:**
```go
package routes

func SetupHRISEmployeeRoutes(router fiber.Router) {
    employee := router.Group("/hris/employees")
    
    employee.Get("/", handlers.GetEmployees)
    employee.Post("/", middleware.Authorize("hris.employee.create"), handlers.CreateEmployee)
    employee.Get("/:id", handlers.GetEmployee)
    employee.Put("/:id", middleware.Authorize("hris.employee.update"), handlers.UpdateEmployee)
    employee.Delete("/:id", middleware.Authorize("hris.employee.delete"), handlers.DeleteEmployee)
}
```

---

## 3. View/UI Organization (WAJIB)

### Prinsip Dasar

- **1 page file = 1 page/view** (maksimal 500 baris)
- Pages **WAJIB** dipecah ke partials/components untuk section yang reusable atau panjang
- Setiap partial/component harus punya **1 tanggung jawab**
- Jika page mendekati 500 baris, **WAJIB** extract ke partials

### Laravel Blade (Monolith)

```
resources/views/pages/hris/employee/
├── index.blade.php                  (200 baris - main page)
├── create.blade.php                 (150 baris)
├── edit.blade.php                   (150 baris)
├── show.blade.php                   (300 baris)
├── form.blade.php                   (400 baris - shared form)
│   ├── @include('pages.hris.employee.partials.form_personal')
│   ├── @include('pages.hris.employee.partials.form_employment')
│   ├── @include('pages.hris.employee.partials.form_documents')
│   └── @include('pages.hris.employee.partials.form_attachments')
└── partials/
    ├── form_personal.blade.php      (100 baris - Personal data section)
    ├── form_employment.blade.php    (120 baris - Employment data section)
    ├── form_documents.blade.php     (80 baris - Documents upload section)
    ├── form_attachments.blade.php   (90 baris - Attachments section)
    ├── show_tabs_regular.blade.php  (50 baris - Regular employee tabs)
    ├── show_tabs_harian.blade.php   (67 baris - Daily worker tabs)
    └── attachment_table.blade.php   (55 baris - Reusable attachment table)
```

**Contoh form.blade.php:**
```blade
@extends('layouts.app')

@section('content')
<div class="container">
    <form action="{{ $action }}" method="POST" enctype="multipart/form-data">
        @csrf
        @if(isset($employee))
            @method('PUT')
        @endif
        
        {{-- Personal Data Section --}}
        @include('pages.hris.employee.partials.form_personal', ['employee' => $employee ?? null])
        
        {{-- Employment Data Section --}}
        @include('pages.hris.employee.partials.form_employment', ['employee' => $employee ?? null])
        
        {{-- Documents Upload Section --}}
        @include('pages.hris.employee.partials.form_documents', ['employee' => $employee ?? null])
        
        {{-- Attachments Section --}}
        @include('pages.hris.employee.partials.form_attachments', ['employee' => $employee ?? null])
        
        <div class="mt-4">
            <button type="submit" class="btn btn-primary">{{ $submitText ?? 'Save' }}</button>
            <a href="{{ route('hris.employee.index') }}" class="btn btn-secondary">Cancel</a>
        </div>
    </form>
</div>
@endsection
```

**Contoh partials/form_personal.blade.php:**
```blade
<div class="card mb-4">
    <div class="card-header">
        <h5>Personal Information</h5>
    </div>
    <div class="card-body">
        <div class="row">
            <div class="col-md-6">
                <div class="mb-3">
                    <label class="form-label">Full Name <span class="text-danger">*</span></label>
                    <input type="text" name="name" class="form-control @error('name') is-invalid @enderror" 
                           value="{{ old('name', $employee->name ?? '') }}" required>
                    @error('name')
                        <div class="invalid-feedback">{{ $message }}</div>
                    @enderror
                </div>
            </div>
            <div class="col-md-6">
                <div class="mb-3">
                    <label class="form-label">Email</label>
                    <input type="email" name="email" class="form-control @error('email') is-invalid @enderror" 
                           value="{{ old('email', $employee->email ?? '') }}">
                    @error('email')
                        <div class="invalid-feedback">{{ $message }}</div>
                    @enderror
                </div>
            </div>
        </div>
        {{-- More fields... --}}
    </div>
</div>
```

### React (Fullstack Frontend)

```
src/pages/hris/employee/
├── EmployeeList.tsx                 (200 baris - main page)
├── EmployeeForm.tsx                 (300 baris - form wrapper)
│   ├── <PersonalDataSection />
│   ├── <EmploymentDataSection />
│   ├── <DocumentsSection />
│   └── <AttachmentsSection />
├── EmployeeDetail.tsx               (250 baris)
└── components/
    ├── PersonalDataSection.tsx      (120 baris)
    ├── EmploymentDataSection.tsx    (140 baris)
    ├── DocumentsSection.tsx         (100 baris)
    ├── AttachmentsSection.tsx       (110 baris)
    ├── EmployeeTable.tsx            (150 baris - reusable)
    └── EmployeeFilters.tsx          (80 baris - reusable)
```

**Contoh EmployeeForm.tsx:**
```tsx
import { useForm } from 'react-hook-form';
import PersonalDataSection from './components/PersonalDataSection';
import EmploymentDataSection from './components/EmploymentDataSection';
import DocumentsSection from './components/DocumentsSection';
import AttachmentsSection from './components/AttachmentsSection';

interface EmployeeFormProps {
  employee?: Employee;
  onSubmit: (data: EmployeeFormData) => void;
}

export default function EmployeeForm({ employee, onSubmit }: EmployeeFormProps) {
  const { control, handleSubmit, watch } = useForm<EmployeeFormData>({
    defaultValues: employee ?? {},
  });

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="space-y-6">
      <PersonalDataSection control={control} />
      <EmploymentDataSection control={control} watch={watch} />
      <DocumentsSection control={control} employeeId={employee?.id} />
      <AttachmentsSection control={control} employeeId={employee?.id} />
      
      <div className="flex justify-end gap-3">
        <button type="button" className="btn-secondary">Cancel</button>
        <button type="submit" className="btn-primary">Save</button>
      </div>
    </form>
  );
}
```

**Contoh components/PersonalDataSection.tsx:**
```tsx
import { Control, Controller } from 'react-hook-form';
import { EmployeeFormData } from '../types';

interface Props {
  control: Control<EmployeeFormData>;
}

export default function PersonalDataSection({ control }: Props) {
  return (
    <div className="card">
      <h3 className="card-title">Personal Information</h3>
      <div className="card-body">
        <div className="grid grid-cols-2 gap-4">
          <Controller
            name="name"
            control={control}
            rules={{ required: 'Name is required' }}
            render={({ field, fieldState }) => (
              <div>
                <label>Full Name *</label>
                <input {...field} className={`form-input ${fieldState.error ? 'error' : ''}`} />
                {fieldState.error && <span className="error-text">{fieldState.error.message}</span>}
              </div>
            )}
          />
          {/* More fields... */}
        </div>
      </div>
    </div>
  );
}
```

### Vue.js (Fullstack Frontend)

```
src/pages/hris/employee/
├── EmployeeList.vue                 (200 baris)
├── EmployeeForm.vue                 (250 baris)
│   ├── <PersonalDataSection />
│   ├── <EmploymentDataSection />
│   └── <AttachmentsSection />
└── components/
    ├── PersonalDataSection.vue      (130 baris)
    ├── EmploymentDataSection.vue    (150 baris)
    └── AttachmentsSection.vue       (120 baris)
```

**Contoh EmployeeForm.vue:**
```vue
<template>
  <form @submit.prevent="handleSubmit" class="space-y-6">
    <PersonalDataSection v-model="formData.personal" :errors="errors.personal" />
    <EmploymentDataSection v-model="formData.employment" :errors="errors.employment" />
    <AttachmentsSection v-model="formData.attachments" :employee-id="employeeId" />
    
    <div class="flex justify-end gap-3">
      <button type="button" @click="$emit('cancel')" class="btn-secondary">Cancel</button>
      <button type="submit" class="btn-primary">Save</button>
    </div>
  </form>
</template>

<script setup lang="ts">
import { ref } from 'vue';
import PersonalDataSection from './components/PersonalDataSection.vue';
import EmploymentDataSection from './components/EmploymentDataSection.vue';
import AttachmentsSection from './components/AttachmentsSection.vue';

const props = defineProps<{ employee?: Employee }>();
const emit = defineEmits(['submit', 'cancel']);

const formData = ref({
  personal: props.employee?.personal ?? {},
  employment: props.employee?.employment ?? {},
  attachments: [],
});

const handleSubmit = () => {
  emit('submit', formData.value);
};
</script>
```

### Nuxt.js (Fullstack Frontend)

```
pages/hris/employee/
├── index.vue                        (150 baris - list page)
├── create.vue                       (100 baris - create wrapper)
├── [id]/
│   ├── index.vue                    (200 baris - detail page)
│   └── edit.vue                     (100 baris - edit wrapper)
└── components/
    ├── EmployeeForm.vue             (300 baris - shared form)
    │   ├── <PersonalSection />
    │   └── <EmploymentSection />
    ├── PersonalSection.vue          (130 baris)
    └── EmploymentSection.vue        (150 baris)
```

---

## 4. Separation of Concerns

### Layer Architecture (WAJIB)

Setiap aplikasi HARUS mengikuti layer architecture:

```
HTTP Request
    ↓
Controller (HTTP layer only)
    ↓
Service (Business logic)
    ↓
Repository (Database operations)
    ↓
Model (Data structure)
```

### Controller Responsibilities

**Controller HANYA boleh:**
- ✅ Receive HTTP request
- ✅ Validate input (gunakan Form Request)
- ✅ Call Service layer
- ✅ Return HTTP response

**Controller TIDAK boleh:**
- ❌ Business logic
- ❌ Database queries langsung
- ❌ File operations
- ❌ External API calls
- ❌ Complex calculations

### Service Responsibilities

**Service boleh:**
- ✅ Business logic
- ✅ Orchestrate multiple repositories
- ✅ Call external services
- ✅ Complex calculations

**Service TIDAK boleh:**
- ❌ HTTP request/response handling
- ❌ Direct database queries (gunakan Repository)

### Repository Responsibilities

**Repository HANYA boleh:**
- ✅ Database queries
- ✅ Data persistence
- ✅ Query optimization

**Repository TIDAK boleh:**
- ❌ Business logic
- ❌ HTTP handling
- ❌ External API calls

---

## 5. Framework-Specific Guidelines

### Laravel

#### Resource Controllers (WAJIB)

Gunakan Resource Controller untuk CRUD operations:

```php
// routes/web.php
Route::resource('employees', EmployeeController::class);

// app/Http/Controllers/EmployeeController.php
class EmployeeController extends Controller {
    public function index() {}      // GET /employees
    public function create() {}     // GET /employees/create
    public function store() {}      // POST /employees
    public function show() {}       // GET /employees/{id}
    public function edit() {}       // GET /employees/{id}/edit
    public function update() {}     // PUT /employees/{id}
    public function destroy() {}    // DELETE /employees/{id}
}
```

#### Form Requests (WAJIB untuk Validation)

```php
// JANGAN validasi di controller
public function store(Request $request) {
    $request->validate([
        'name' => 'required|string|max:255',
        'email' => 'required|email|unique:employees',
        // 50 baris validation rules...
    ]);
}

// GUNAKAN Form Request
php artisan make:request StoreEmployeeRequest

// app/Http/Requests/StoreEmployeeRequest.php
class StoreEmployeeRequest extends FormRequest {
    public function rules(): array {
        return [
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'unique:employees'],
        ];
    }
}

// Controller jadi clean
public function store(StoreEmployeeRequest $request) {
    $this->employeeService->create($request->validated());
}
```

#### Service Layer Pattern

```php
// app/Services/EmployeeService.php
class EmployeeService {
    public function __construct(
        private EmployeeRepository $repository,
        private DocumentService $documentService,
        private NotificationService $notification
    ) {}
    
    public function createEmployee(array $data): Employee {
        return DB::transaction(function () use ($data) {
            $employee = $this->repository->create($data);
            $this->documentService->uploadDocuments($employee, $data['documents']);
            $this->notification->sendWelcomeEmail($employee);
            return $employee;
        });
    }
}
```

#### Repository Pattern

```php
// app/Repositories/EmployeeRepository.php
class EmployeeRepository {
    public function create(array $data): Employee {
        return Employee::create($data);
    }
    
    public function findByEmail(string $email): ?Employee {
        return Employee::where('email', $email)->first();
    }
    
    public function getActiveEmployees(): Collection {
        return Employee::where('status', 'active')
            ->orderBy('name')
            ->get();
    }
}
```

### Express.js / Node.js

#### Controller-Service Pattern

```javascript
// routes/employees.js
router.post('/', employeeController.create);

// controllers/employeeController.js
class EmployeeController {
    constructor(employeeService) {
        this.employeeService = employeeService;
    }
    
    async create(req, res, next) {
        try {
            const employee = await this.employeeService.create(req.body);
            res.status(201).json(employee);
        } catch (error) {
            next(error);
        }
    }
}

// services/employeeService.js
class EmployeeService {
    constructor(employeeRepository) {
        this.employeeRepository = employeeRepository;
    }
    
    async create(data) {
        this.validate(data);
        return await this.employeeRepository.create(data);
    }
}
```

### Go (Fiber/Gin/Echo)

#### Handler-Service Pattern

```go
// handlers/employee_handler.go
type EmployeeHandler struct {
    service *services.EmployeeService
}

func (h *EmployeeHandler) Create(c *fiber.Ctx) error {
    var req CreateEmployeeRequest
    if err := c.BodyParser(&req); err != nil {
        return c.Status(400).JSON(fiber.Map{"error": "Invalid request"})
    }
    
    employee, err := h.service.CreateEmployee(req)
    if err != nil {
        return c.Status(500).JSON(fiber.Map{"error": err.Error()})
    }
    
    return c.Status(201).JSON(employee)
}

// services/employee_service.go
type EmployeeService struct {
    repo *repositories.EmployeeRepository
}

func (s *EmployeeService) CreateEmployee(req CreateEmployeeRequest) (*models.Employee, error) {
    if err := s.validate(req); err != nil {
        return nil, err
    }
    return s.repo.Create(req.ToModel())
}
```

---

## 6. Anti-Patterns yang HARUS Dihindari

### 1. God Controller

```php
// ❌ SALAH: Controller 3000+ baris
class EmployeeController {
    public function store(Request $request) {
        // Validation (100 lines)
        // Business logic (200 lines)
        // Database operations (150 lines)
        // File uploads (100 lines)
        // Notifications (80 lines)
        // PDF generation (120 lines)
    }
}
```

**Solusi:** Extract ke Service, Repository, dan specialized classes.

### 2. Fat Model

```php
// ❌ SALAH: Model dengan business logic
class Employee extends Model {
    public function calculateSalary() {
        // 100 baris perhitungan gaji
    }
    
    public function generateReport() {
        // 150 baris report generation
    }
}
```

**Solusi:** Pindahkan business logic ke Service class.

### 3. Nested Conditionals

```php
// ❌ SALAH: Deep nesting
public function process($data) {
    if ($data['type'] == 'A') {
        if ($data['status'] == 'active') {
            if ($data['amount'] > 1000) {
                // logic
            }
        }
    }
}

// ✅ BENAR: Early return
public function process($data) {
    if ($data['type'] !== 'A') {
        return;
    }
    if ($data['status'] !== 'active') {
        return;
    }
    if ($data['amount'] <= 1000) {
        return;
    }
    // logic
}
```

### 4. Magic Numbers

```php
// ❌ SALAH
if ($employee->type === 1) {
    $salary = $base * 1.5;
}

// ✅ BENAR
private const EMPLOYEE_TYPE_PERMANENT = 1;
private const SALARY_MULTIPLIER_PERMANENT = 1.5;

if ($employee->type === self::EMPLOYEE_TYPE_PERMANENT) {
    $salary = $base * self::SALARY_MULTIPLIER_PERMANENT;
}
```

---

## 7. Refactoring Checklist

Sebelum commit, AI WAJIB memeriksa:

- [ ] **File size**: Tidak ada file yang melebihi batas maksimal
- [ ] **Function size**: Tidak ada function yang > 50 baris
- [ ] **Class responsibilities**: Setiap class hanya punya 1 tanggung jawab
- [ ] **Dependencies**: Inject dependencies, jangan instantiate langsung
- [ ] **Validation**: Gunakan Form Request (Laravel) atau validation middleware
- [ ] **Business logic**: Tidak ada business logic di Controller
- [ ] **Database queries**: Tidak ada raw queries di Controller
- [ ] **Error handling**: Proper error handling dengan specific exceptions
- [ ] **Code duplication**: Extract duplicated code ke helper/service
- [ ] **Comments**: Jelaskan WHY, bukan WHAT

---

## 8. Code Review Questions

Sebelum menyelesaikan task, AI WAJIB bertanya pada diri sendiri:

1. **Apakah file ini terlalu besar?** (> 1000 baris untuk controller)
2. **Apakah function ini terlalu panjang?** (> 50 baris)
3. **Apakah class ini punya terlalu banyak tanggung jawab?**
4. **Apakah ada code yang bisa di-extract ke Service/Repository?**
5. **Apakah validation sudah dipisahkan ke Form Request?**
6. **Apakah ada business logic di Controller?**
7. **Apakah ada database queries langsung di Controller?**
8. **Apakah code ini mudah di-test?**
9. **Apakah code ini mudah dipahami developer lain?**
10. **Apakah code ini mengikuti framework conventions?**

Jika jawaban "TIDAK" untuk pertanyaan 1-4 atau "YA" untuk pertanyaan 5-8, **WAJIB refactor sebelum commit**.

---

## 9. Tools untuk Detect Code Smells

### PHP (Laravel)

```bash
# PHPStan - Static analysis
./vendor/bin/phpstan analyse app --level=6

# PHP_CodeSniffer - Coding standards
./vendor/bin/phpcs --standard=PSR12 app/

# PHPMD - Mess detector
./vendor/bin/phpmd app text cleancode,codesize,controversial,design,naming,unusedcode
```

### JavaScript/TypeScript

```bash
# ESLint
npx eslint src/

# SonarJS
npx sonarjs src/
```

### Go

```bash
# golangci-lint
golangci-lint run

# go vet
go vet ./...
```

---

## 10. Contoh Refactoring Real-World

### Kasus: HrisEmployeeController (3580 baris, 43 functions)

**Struktur yang BENAR:**

```
app/
├── Http/
│   ├── Controllers/
│   │   ├── HRIS/
│   │   │   ├── Employee/
│   │   │   │   ├── EmployeeController.php (Resource Controller - 150 baris)
│   │   │   │   ├── EmployeeDailyController.php (100 baris)
│   │   │   │   ├── EmployeeExitController.php (100 baris)
│   │   │   │   └── EmployeeAttachmentController.php (150 baris)
│   ├── Requests/
│   │   ├── HRIS/
│   │   │   ├── StoreEmployeeRequest.php
│   │   │   ├── UpdateEmployeeRequest.php
│   │   │   └── RenewEmployeeRequest.php
├── Services/
│   ├── HRIS/
│   │   ├── EmployeeService.php (300 baris)
│   │   ├── EmployeeDocumentService.php (200 baris)
│   │   ├── EmployeeNotificationService.php (150 baris)
│   │   └── EmployeeExportService.php (200 baris)
├── Repositories/
│   ├── HRIS/
│   │   └── EmployeeRepository.php (250 baris)
```

**Hasil:**
- 1 file 3580 baris → 10+ files dengan masing-masing < 300 baris
- Setiap file punya 1 tanggung jawab
- Mudah di-test
- Mudah di-maintain
- Mengikuti Laravel conventions

---

## 11. Enforcement

AI WAJIB:
1. **Check file size** sebelum commit
2. **Refactor** jika file melebihi batas
3. **Document** refactoring yang dilakukan di commit message
4. **Report** di task report jika menemukan code smell yang perlu refactoring

Jika AI menemukan file existing yang melanggar standar ini:
1. Laporkan di task report
2. Usulkan refactoring plan
3. Minta approval user sebelum refactor
4. Lakukan refactoring bertahap (jangan sekaligus)

---

**Last Updated:** 2026-06-09  
**Version:** 1.1  
**Status:** Active
