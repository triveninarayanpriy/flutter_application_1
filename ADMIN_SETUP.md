# Admin Panel Setup Guide

## Overview
The SEJULINK Admin Panel provides secure access to verification approval and listing moderation features. Only users with `isAdmin: true` in their Firestore user document can access the admin panel.

## Setting Up Your Admin Account

### Step 1: Get Your User ID
1. Sign in to the app with your account: `ambitiousengineers@gmail.com`
2. Open Firebase Console → Firestore Database
3. Navigate to the `users` collection
4. Find your user document (search by email)
5. Copy your document ID (this is your `userId`)

### Step 2: Grant Admin Access
Add the `isAdmin` field to your user document in Firestore:

```json
{
  "email": "ambitiousengineers@gmail.com",
  "name": "Your Name",
  "isAdmin": true,
  "isVerified": true,
  ...other fields
}
```

**Important:** Set `isAdmin` to `true` (boolean), not a string.

### Step 3: Access the Admin Panel
1. Open the SEJULINK app
2. Navigate to the **Profile** tab
3. Scroll to the bottom of the Account section
4. You should now see a purple **"Admin Panel"** tile
5. Tap it to access the admin dashboard

## Admin Panel Features

### 1. Verifications Tab
- View all pending student ID verification requests
- See submitted ID card images
- **Approve**: Sets `isVerified: true` and removes pending status
- **Reject**: Deletes ID card and allows user to re-upload

### 2. All Listings Tab
- View all marketplace listings from all users
- See item details (title, price, category, condition)
- **Delete**: Remove inappropriate or violating listings
- Confirmation dialog prevents accidental deletions

## Security Features

### AdminGuard
- Wraps all admin routes with real-time permission checking
- Monitors Firestore `users/{userId}/isAdmin` field
- Automatically denies access if `isAdmin` is `false` or missing
- Shows "Access Denied" screen for unauthorized users

### Hidden Entry Point
- Admin Panel tile only appears in Profile screen if user is admin
- Uses StreamBuilder to check admin status in real-time
- Non-admin users never see the admin panel option

## Database Fields Reference

### User Document (`users/{userId}`)
```json
{
  "email": "user@nitp.ac.in",
  "name": "Student Name",
  "isAdmin": false,              // Set to true for admin access
  "isVerified": false,            // Student verification status
  "isVerificationPending": false, // True when ID submitted, awaiting approval
  "idCardUrl": "...",             // Firebase Storage URL of ID card
  "verifiedAt": Timestamp,        // When verification was approved
  "rejectedAt": Timestamp         // When verification was rejected
}
```

### Listing Document (`listings/{listingId}`)
```json
{
  "title": "Item Title",
  "price": 1500,
  "category": "Electronics",
  "condition": "Like New",
  "location": "Hostel 2",
  "description": "...",
  "imageUrls": ["url1", "url2"],
  "sellerId": "userId",
  "isVerifiedSeller": true,
  "timestamp": FieldValue.serverTimestamp()
}
```

## Troubleshooting

### Admin Panel Tile Not Showing
1. Verify `isAdmin: true` is set in Firestore (boolean, not string)
2. Sign out and sign back in
3. Check Firebase Console for correct field name (case-sensitive)
4. Ensure you're using the correct account email

### Access Denied Error
1. Confirm `isAdmin` field exists in your user document
2. Check that field value is `true` (boolean)
3. Try restarting the app

### Verification Requests Not Showing
Users must:
1. Upload an ID card via "Get Verified" in Profile
2. ID upload sets `isVerificationPending: true`
3. Only pending verifications appear in admin panel

## Best Practices

### Verification Approval
- Verify ID card matches NITP student ID format
- Check that name on ID matches user profile name
- Approve only legitimate NITP students
- Use Reject for unclear/invalid IDs (user can re-upload)

### Listing Moderation
- Delete listings that violate community guidelines
- Remove spam, duplicates, or prohibited items
- Consider warning users before deletion (future feature)

## Technical Notes

### Real-Time Updates
- Admin dashboard uses StreamBuilder for live data
- Verification approvals/rejections reflect immediately
- Deleted listings disappear from all users instantly

### Error Handling
- All operations wrapped in try-catch blocks
- SnackBar feedback for success/failure
- Confirmation dialogs prevent accidental actions

## Support
For technical issues with the admin panel, contact the development team or check Firebase Console logs.
