# Implementation Plan - File Upload & Knowledge Base

## Goal Description
Add functionality to upload files/images to tickets and implement a Knowledge Base for storing and retrieving articles.

## User Review Required
> [!IMPORTANT]
> You will need to create a Storage Bucket in Supabase named `ticket-attachments` and set it to Public (or configure RLS). I will provide the SQL to do this.

## Proposed Changes

### Backend (Supabase)
- **Storage**: Create `ticket-attachments` bucket.
- **Database**:
    - Add `attachments` column (text array) to `tickets` and `ticket_messages` tables (or just `ticket_messages` if we treat the initial description as a message).
    - Ensure `knowledge_base` table exists (already in schema, need to verify usage).

### Frontend (Next.js)

#### [MODIFY] [app/tickets/create/page.tsx](file:///c:/Users/WINDOWS%2011/.gemini/antigravity/scratch/support-ticket-app/app/tickets/create/page.tsx)
- Add file input field.
- Implement upload logic to Supabase Storage.
- Save file URL in the ticket record.

#### [MODIFY] [app/tickets/[id]/page.tsx](file:///c:/Users/WINDOWS%2011/.gemini/antigravity/scratch/support-ticket-app/app/tickets/[id]/page.tsx)
- Display attached files.
- Allow uploading files in new messages.

#### [MODIFY] [app/kb/page.tsx](file:///c:/Users/WINDOWS%2011/.gemini/antigravity/scratch/support-ticket-app/app/kb/page.tsx)
- Implement list of articles.
- Implement search functionality.
- Add "Create Article" button (Admin only).

#### [NEW] [app/kb/create/page.tsx](file:///c:/Users/WINDOWS%2011/.gemini/antigravity/scratch/support-ticket-app/app/kb/create/page.tsx)
- Form to create new KB articles.

## Verification Plan

### Manual Verification
1.  **File Upload**:
    - Create a ticket and attach an image.
    - Verify image appears in the ticket details.
    - Add a comment with an attachment.
    - Verify attachment appears.
2.  **Knowledge Base**:
    - Create an article.
    - Search for it.
    - Verify it appears in the list.
