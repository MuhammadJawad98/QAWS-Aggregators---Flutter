# Build a Production-Quality Order Management Mobile App

Act as a **world-class senior mobile UI/UX designer, Flutter architect, and software engineer**.

Build a complete, polished, production-ready mobile application based on the requirements below.

The backend API is **NOT available yet**, so for now build the entire application using **dummy/mock data**, but architect everything so that the dummy repository can later be replaced with real APIs with minimal changes.

Do NOT create a basic demo app. The application should look and feel like a **premium enterprise mobile application** that could be shipped to the App Store and Google Play.

---

# 1. Technology & Architecture

Use:

* Flutter
* Dart
* Clean Architecture
* Feature-based folder structure
* Provider for state management
* Dio for networking/API layer
* GoRouter or another clean routing solution
* Repository pattern
* Models/entities separated from UI
* Local/mock data source for now
* Camera/image_picker for images
* Proper permission handling
* Responsive UI
* Light theme initially, but structure the theme so dark mode can easily be added later

Architecture should make this future transition easy:

```text
Mock API
    ↓
Repository
    ↓
Provider / State Management
    ↓
UI
```

Later:

```text
Real API
    ↓
Repository
    ↓
Provider
    ↓
UI
```

The UI must NOT directly depend on mock data.

---

# 2. Application Flow

The main application flow should be:

```text
Splash
   ↓
Login
   ↓
Home / Orders
   ↓
Order Detail
   ↓
Upload Order Images
   ↓
Review Images
   ↓
Submit
   ↓
Success
```

Handle authentication state properly so the app can later support real login/session APIs.

---

# 3. Splash Screen

Create a premium splash screen.

Requirements:

* App logo
* App name
* Elegant animation
* Subtle loading indicator
* Smooth transition to Login/Home
* No unnecessary elements
* Professional enterprise look

Use the theme colors from a centralized `AppColors` class.

Do NOT hardcode colors throughout the application.

---

# 4. Login Screen

Create a beautiful modern login screen.

Include:

* App logo
* Welcome headline
* Email/username field
* Password field
* Show/hide password
* Login button
* Loading state
* Validation
* Error state
* Keyboard handling
* Forgot password UI placeholder
* Remember-me option if appropriate

Validation:

* Empty username/email
* Invalid email if email login is used
* Empty password
* Proper error messages

When login is pressed, use a mock authentication repository.

Example dummy credentials can be:

```text
Email:
demo@example.com

Password:
123456
```

Show a realistic loading state before navigating to Home.

---

# 5. Home Screen — Orders

This is the most important screen.

Create a **premium order management dashboard**, NOT a basic ListView.

The screen should contain:

### Header

* Greeting
* User name
* Profile/avatar
* Notification icon
* Optional date/context
* Clean modern layout

### Summary Section

Show compact statistics such as:

* Total Orders
* Pending
* Completed
* Submitted

Use attractive cards/chips without making the screen visually crowded.

### Search

Implement local search.

Search should work instantly without API calls.

Search across:

* Order ID
* Customer name
* Phone number
* Address
* Status

Example:

```text
Search orders...
```

### Filters

Create a professional filter UI.

Filters:

* All
* Pending
* In Progress
* Completed
* Submitted

Optional:

* Date
* Customer
* Order type

The filtering must work locally against dummy data.

### Sorting

Provide useful sorting options:

* Newest
* Oldest
* Order ID
* Customer name

### Order List

Create beautiful order cards.

Each card should show:

* Order ID
* Customer name
* Order date/time
* Order amount
* Status
* Number of required images
* Image submission status
* Relevant short information
* Chevron/navigation indicator

Example:

```text
#ORD-10452
Ahmed Ali

Today, 10:42 AM

SAR 245.00

[Pending]
3 images required
```

Do not make cards childish or overly colorful.

Use:

* Proper spacing
* Typography hierarchy
* Subtle borders/shadows
* Status badges
* Consistent radius
* Professional icons
* Strong visual hierarchy

Cards should be easy to scan quickly.

---

# 6. Home Screen States

Handle ALL important states.

### Loading

Use skeleton loaders instead of a generic spinner wherever appropriate.

### Empty

If no orders exist:

Show:

* Illustration/icon
* "No orders found"
* Helpful explanation
* Reset filters button

### Search Empty

If search returns nothing:

```text
No matching orders

Try a different order ID, customer name, or status.
```

### Error

Create a professional error state:

```text
Something went wrong

We couldn't load your orders.

Try Again
```

### Offline

Prepare the architecture for offline handling.

Show an appropriate offline indicator when required.

---

# 7. Order Detail Screen

Create a premium detailed order screen.

Header:

* Back button
* Order ID
* Status
* Optional more menu

Sections:

### Order Overview

Show:

* Order ID
* Order date
* Status
* Amount
* Order type

### Customer Information

Show:

* Customer name
* Phone
* Email if available
* Address

Provide appropriate action icons where useful.

### Order Information

Show realistic order information using dummy data.

For example:

```text
Items
────────────────
Product A       x2
Product B       x1
Product C       x3
```

### Delivery / Additional Information

Show:

* Address
* Notes
* Delivery information
* Other relevant metadata

---

# 8. Image Upload Requirement

The user must upload **exactly 3 images for an order**.

This functionality should be extremely polished.

Create a dedicated image submission section/screen.

Display:

```text
Upload Order Images

3 images required

[ Image 1 ]
[ Image 2 ]
[ Image 3 ]
```

Each slot should clearly communicate:

* Empty
* Capturing
* Uploaded
* Failed

---

# 9. Camera Integration

Allow users to capture images using the device camera.

When tapping an empty image slot:

Show a clean action sheet:

```text
Add Image

Take Photo
Choose from Gallery
Cancel
```

Use appropriate Flutter packages.

Handle:

* Camera permission denied
* Camera permission permanently denied
* Gallery permission denied
* User cancels camera
* User cancels gallery
* Image selection failure
* Invalid image
* Large image

Do not crash under any circumstances.

---

# 10. Image Preview

After selecting an image:

Show a high-quality preview.

Each uploaded image should allow:

* Preview
* Replace
* Delete

Use a confirmation dialog before deleting.

Example:

```text
Remove this image?

This image will be removed from the submission.

Cancel     Remove
```

---

# 11. Exactly 3 Images Validation

The Submit button must remain disabled until exactly 3 valid images are uploaded.

Show progress:

```text
2 of 3 images uploaded
```

When all images are uploaded:

```text
3 of 3 images ready
```

Submit button becomes active.

Do NOT allow submission with:

* 0 images
* 1 image
* 2 images
* Invalid images

---

# 12. Image Compression

Architect image handling properly.

Before submission:

* Compress images
* Resize oversized images
* Preserve reasonable quality
* Avoid excessive memory usage

The image-processing logic must be separated from UI.

Create something like:

```text
ImageService
ImageRepository
ImageUploadState
```

so real upload APIs can later be connected easily.

---

# 13. Submit Flow

When user presses Submit:

Show a confirmation/review state.

Example:

```text
Ready to Submit

3 images attached

Order #ORD-10452

Once submitted, these images will be attached
to the order.

Cancel
Submit Images
```

After confirmation:

Show loading state.

Example:

```text
Submitting...

Uploading 3 images
```

Simulate API upload using a mock repository.

Handle:

### Success

Show a beautiful success screen/dialog:

```text
Submission Complete

The 3 images have been successfully
submitted for Order #ORD-10452.

Done
```

### Failure

Show:

```text
Upload Failed

We couldn't submit the images.

Try Again
```

The user should not lose their selected images after a failed submission.

---

# 14. Order Status Updates

After successful submission, update the local mock order state.

For example:

```text
Pending
   ↓
Submitted
```

The Home screen should immediately reflect the new status.

Do not require restarting the application.

---

# 15. Navigation

Create clean navigation.

Recommended:

```text
Splash
Login
Home
Order Detail
Image Submission
Success
```

Handle:

* Back navigation
* Android back button
* Navigation state
* Prevent accidental loss of uploaded images
* Confirmation when leaving an unfinished submission

If the user has uploaded images and tries to leave:

```text
Discard submission?

Your uploaded images will be lost.

Keep Editing
Discard
```

---

# 16. Dummy Data

Create realistic dummy data.

At least 15–20 orders.

Use different:

* Customer names
* Order IDs
* Dates
* Amounts
* Statuses
* Addresses
* Order items

Include orders in every status.

Example statuses:

```text
Pending
In Progress
Completed
Submitted
```

Do NOT repeatedly use the same fake customer.

---

# 17. UI/UX Design Direction

Design this like a **world-class enterprise application**.

Think:

* Stripe
* Linear
* Notion
* Uber
* Airbnb
* Apple-quality interaction design

But do NOT copy any of them.

Use:

### Typography

Strong hierarchy:

* Large page titles
* Medium section titles
* Clear body text
* Small metadata

### Spacing

Use a consistent spacing system:

```text
4
8
12
16
20
24
32
```

### Radius

Use consistent modern corner radius.

### Colors

Use a restrained professional palette.

Example structure:

```dart
AppColors.primary
AppColors.background
AppColors.surface
AppColors.textPrimary
AppColors.textSecondary
AppColors.success
AppColors.warning
AppColors.error
AppColors.border
```

Do not hardcode colors in widgets.

### Components

Create reusable components:

```text
AppButton
AppTextField
AppCard
StatusBadge
SearchBar
FilterChip
OrderCard
EmptyState
ErrorState
LoadingState
ImageSlot
ImagePreview
ConfirmationDialog
AppLoader
```

---

# 18. Responsive Design

The application must work well on:

* Small phones
* Normal phones
* Large phones
* Different Android screen sizes
* iPhone sizes

Avoid hardcoded screen dimensions.

Use:

* MediaQuery where needed
* Flexible
* Expanded
* LayoutBuilder
* SafeArea

Avoid overflow errors.

---

# 19. Accessibility

Implement good accessibility practices:

* Adequate touch targets
* Semantic labels
* Good contrast
* Readable typography
* Do not rely only on color for status
* Buttons must clearly communicate their state

---

# 20. Error Handling

Create centralized error handling.

Handle:

* Network errors
* Authentication errors
* API errors
* Image errors
* Permission errors
* Timeout
* Unknown errors
* Empty responses

Create appropriate exceptions/models.

For example:

```text
AppException
NetworkException
AuthException
ValidationException
ImageException
ServerException
```

The UI should display user-friendly messages.

Never expose raw technical exceptions to the user.

---

# 21. API-Ready Architecture

Although APIs aren't available yet, prepare the project for them.

Create:

```text
ApiClient
ApiEndpoints
AuthRepository
OrderRepository
ImageRepository
MockAuthRepository
MockOrderRepository
MockImageRepository
```

The UI must communicate only with repositories/providers.

Example:

```text
UI
 ↓
OrderProvider
 ↓
OrderRepository
 ↓
MockOrderRepository
```

Later:

```text
UI
 ↓
OrderProvider
 ↓
OrderRepository
 ↓
ApiOrderRepository
 ↓
Dio
 ↓
Backend API
```

The UI should require minimal/no modification when the API is introduced.

---

# 22. Suggested Folder Structure

Use a clean feature-based architecture:

```text
lib/
│
├── core/
│   ├── constants/
│   ├── theme/
│   ├── routing/
│   ├── networking/
│   ├── errors/
│   ├── utils/
│   ├── services/
│   └── widgets/
│
├── features/
│   │
│   ├── auth/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── orders/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   └── image_submission/
│       ├── data/
│       ├── domain/
│       └── presentation/
│
├── app/
│   ├── app.dart
│   └── providers.dart
│
└── main.dart
```

Keep files reasonably sized.

Do not create one massive Dart file.

---

# 23. State Management

Use Provider properly.

Examples:

```text
AuthProvider
OrdersProvider
OrderDetailProvider
ImageSubmissionProvider
```

Each provider should clearly manage:

```text
initial
loading
success
error
```

Avoid unnecessary `setState` for business logic.

Do not put business logic inside UI widgets.

---

# 24. Local Search & Filtering

Search/filtering must be performed efficiently.

Do NOT call the API for every search character.

For now:

```text
allOrders
 ↓
search
 ↓
status filter
 ↓
sort
 ↓
displayedOrders
```

Make this logic reusable so it can later support server-side filtering if needed.

---

# 25. Mock API Delay

Make mock repositories simulate realistic API behavior.

Example:

```text
Login: 800ms
Orders: 1000ms
Order Detail: 600ms
Upload: 1500–2500ms
```

This allows us to properly test loading states.

---

# 26. Important Edge Cases

You MUST handle these cases:

1. User enters wrong login credentials
2. User submits empty login fields
3. Orders are empty
4. Search returns no results
5. Filters return no results
6. Camera permission denied
7. Gallery permission denied
8. User cancels camera
9. User cancels image picker
10. Image upload fails
11. Image upload succeeds
12. User uploads only 1 image
13. User uploads only 2 images
14. User uploads 3 images
15. User replaces an image
16. User deletes an image
17. User leaves before submission
18. User presses Android back during submission
19. App receives an unexpected error
20. Very long customer names
21. Very long addresses
22. Large images
23. Slow device
24. Small screen
25. Keyboard opens
26. Network unavailable
27. Submission fails after images are selected

---

# 27. Code Quality

Follow professional engineering standards.

Requirements:

* Null safety
* Strong typing
* No unnecessary global variables
* No magic numbers
* No hardcoded API URLs
* No business logic inside widgets
* Reusable components
* Meaningful class names
* Meaningful variable names
* Proper comments only where necessary
* Avoid duplicated code
* Avoid unnecessary packages

Run:

```bash
flutter analyze
```

Fix all analyzer issues.

Run tests where appropriate.

The project should compile successfully.

---

# 28. UI Polish Requirements

Before considering the implementation complete, inspect every screen and improve:

* Padding
* Alignment
* Typography
* Icon sizes
* Button sizes
* Loading states
* Empty states
* Error states
* Transitions
* Keyboard behavior
* Scroll behavior
* Safe areas
* Touch targets

The application should feel **finished**, not like a developer prototype.

Avoid:

* Generic Flutter default UI
* Excessive gradients
* Excessive shadows
* Huge rounded cards everywhere
* Random colors
* Childish icons
* Crowded screens
* Tiny text
* Poor spacing

---

# 29. Animations

Use subtle premium animations.

Examples:

* Splash transition
* Page transitions
* Order card appearance
* Filter changes
* Image selection
* Upload progress
* Success state

Animations should be fast and purposeful.

Do not over-animate.

---

# 30. Final Deliverable

Build the complete Flutter project.

Do not stop after creating the architecture.

Implement:

* Splash
* Login
* Authentication mock
* Home
* Order list
* Search
* Filters
* Sorting
* Order detail
* Image upload
* Camera
* Gallery
* Image preview
* Replace/delete
* Exactly 3 image validation
* Submission confirmation
* Mock upload
* Success
* Failure/retry
* Loading states
* Empty states
* Error states
* Permission handling
* Navigation
* State management
* Mock repositories
* API-ready architecture

Use realistic dummy content throughout.

---

# MOST IMPORTANT INSTRUCTION

**Do not ask me unnecessary questions before implementing.**

Make sensible senior-level product decisions yourself.

First inspect the existing project structure and determine whether this is a new Flutter project or an existing project.

Then implement the application incrementally.

After implementation:

1. Run `flutter pub get`
2. Run `dart format`
3. Run `flutter analyze`
4. Fix all errors and warnings
5. Verify navigation
6. Verify all major UI states
7. Verify image selection/camera flow
8. Verify exactly-3-image validation
9. Verify mock submission
10. Verify that the project builds successfully

At the end, provide a concise summary of:

* Architecture created
* Screens created
* Packages added
* Main reusable components
* Mock API/repository structure
* How real APIs can be connected later
* Any remaining limitations

**Build it like you are preparing the foundation for a real production application, not a coding demo.**
