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

**Catatan Penting:**
- Batas di atas adalah **maksimal absolut**. Jika file mendekati batas, pertimbangkan refactor.
- **Separation of Concerns lebih penting dari line count**. Controller 800 baris dengan logic yang terstruktur lebih baik dari controller 200 baris yang campur aduk.
- Untuk project kompleks (multi-tenant, many roles, complex workflows), controller bisa lebih panjang selama tetap maintainable.
- Jika controller >1000 baris, **WAJIB** extract ke Service layer dan pertimbangkan split controller.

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

## 2. Separation of Concerns

### Layer Architecture (WAJIB)

Setiap aplikasi HARUS mengikuti分层 architecture:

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

## 3. Framework-Specific Guidelines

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

## 4. Anti-Patterns yang HARUS Dihindari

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

## 5. Refactoring Checklist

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

## 6. Code Review Questions

Sebelum menyelesaikan task, AI WAJIB bertanya pada diri sendiri:

1. **Apakah file ini terlalu besar?** (> 300 baris untuk controller)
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

## 7. Tools untuk Detect Code Smells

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

## 8. Contoh Refactoring Real-World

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

## 9. Enforcement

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
**Version:** 1.0  
**Status:** Active
