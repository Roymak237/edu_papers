# Changelog

All notable changes to the EduPapers application will be documented in this file.

## [Unreleased]

### Added
- **Paper Approval Animation**: When an admin approves a paper in the moderation section, a green tick animation is now displayed for 800 milliseconds before the paper disappears from the list. This provides visual feedback to the admin that the approval action was successful.

### Paper Management System
- **Admin Upload Flow**: Admin uploaded papers are automatically set to 'approved' status and appear immediately in all users' libraries without requiring approval.
- **Student Upload Flow**: Student uploaded papers are set to 'pending' status and require admin approval before appearing in other users' libraries.
- **Library Display**: 
  - All users see approved papers in the library
  - Students see their own pending papers (marked as "Pending Approval")
  - Pending papers from other users are not visible
- **Moderation Section**: 
  - Admins see all pending papers in the moderation section
  - Approved papers are automatically removed from the moderation section
  - Green tick animation confirms successful approval

### User Access Control
- **Paper Download**: Users can download papers based on:
  - Paper approval status
  - Quiz completion requirements
  - Uploader access (uploaders can always access their own papers)
- **Admin Privileges**: Admins can access all approved papers without quiz requirements

### XP and Badge System
- **Paper Approval Reward**: When a student's paper is approved, they receive:
  - 100 XP points
  - A silver badge
