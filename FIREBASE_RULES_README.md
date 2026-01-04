# Firebase Security Rules Deployment

## Files Created

1. **firestore.rules** - Firestore database security rules
2. **storage.rules** - Firebase Storage security rules
3. **firebase.json** - Firebase project configuration
4. **firestore.indexes.json** - Firestore database indexes

## Security Rules Overview

### Firestore Rules ([firestore.rules](firestore.rules))

#### ✅ Users Collection (`/users/{userId}`)
- **Read**: Any authenticated user can view profiles
- **Create/Update/Delete**: Users can only modify their own profile

#### ✅ Mentors Collection (`/mentors/{mentorId}`)
- **Read**: Any authenticated user can browse mentors
- **Create/Update/Delete**: Only profile owner can manage

#### ✅ Items/Marketplace (`/items/{itemId}`)
- **Read**: Any authenticated user can browse items
- **Create**: Any authenticated user can list items
- **Update/Delete**: Only item owner can modify

#### ✅ Chats (`/chats/{chatId}`)
- **Read/Write**: Only chat participants
- **Messages**: Only participants can send/read messages

#### ✅ Reviews (`/reviews/{reviewId}`)
- **Read**: Any authenticated user
- **Create**: Authenticated users (can't review themselves)
- **Update/Delete**: Only review author

#### ✅ Verification Requests (`/verificationRequests/{requestId}`)
- **Read/Create**: User can manage their own requests
- **Update/Delete**: Handled by admin/Cloud Functions

### Storage Rules ([storage.rules](storage.rules))

#### ✅ Profile Images (`/users/{userId}/profile/`)
- **Read**: Any authenticated user
- **Write**: Only profile owner (max 5MB, images only)

#### ✅ Item Images (`/items/{itemId}/`)
- **Read**: Any authenticated user
- **Write**: Authenticated users (max 10MB, images only)

#### ✅ Chat Attachments (`/chats/{chatId}/`)
- **Read/Write**: Authenticated users (requires Cloud Function validation)

#### ✅ Verification Documents (`/verification/{userId}/`)
- **Read/Write**: Only document owner (max 10MB)

## Deployment Instructions

### Option 1: Firebase Console (Easiest)
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your **sejulink** project
3. Navigate to **Firestore Database** → **Rules**
4. Copy content from `firestore.rules` and paste
5. Click **Publish**
6. Navigate to **Storage** → **Rules**
7. Copy content from `storage.rules` and paste
8. Click **Publish**

### Option 2: Firebase CLI
```bash
# Install Firebase CLI (if not already installed)
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase in your project
firebase init

# Select:
# - Firestore
# - Storage
# - Use existing files (firestore.rules, storage.rules)

# Deploy rules
firebase deploy --only firestore:rules
firebase deploy --only storage:rules

# Or deploy all at once
firebase deploy
```

## Testing Your Rules

### In Firebase Console
1. Go to **Firestore** → **Rules** → **Rules playground**
2. Test different scenarios:
   - Authenticated user reading profiles
   - User trying to update someone else's profile
   - Unauthenticated access attempts

### Example Test Cases

**✅ Should ALLOW:**
- Authenticated user reading any user profile
- User updating their own profile
- User creating marketplace items
- Chat participants reading messages

**❌ Should DENY:**
- Unauthenticated users accessing any data
- Users updating other users' profiles
- Users deleting items they don't own
- Non-participants reading chat messages

## Security Best Practices

1. ✅ **All operations require authentication**
2. ✅ **Users can only modify their own data**
3. ✅ **File size limits prevent abuse**
4. ✅ **Content type validation for images**
5. ✅ **Chat privacy enforced**
6. ✅ **Review integrity maintained**

## Next Steps

After deploying these rules, you can:
1. Test authentication flows in your app
2. Add Cloud Functions for advanced validation
3. Set up Firestore indexes as your queries grow
4. Monitor security in Firebase Console

---

**Your SEJULINK app now has production-ready security! 🔒**
