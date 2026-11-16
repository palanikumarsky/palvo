class AppConstants {
  // App
  static const String appName = "Palvo";
  static const String bundleId = "com.palvo.app";
  static const String tagline = "People Always Linked, Verified Online";

  // Navigation
  static const String home = "Home";
  static const String profile = "Profile";
  static const String dms = "DMs";
  static const String threads = "Threads";
  static const String you = "You";

  // Profile
  static const String appearance = "Appearance";
  static const String theme = "Theme";
  static const String themeSystem = "System";
  static const String themeLight = "Light";
  static const String themeDark = "Dark";
  static const String mySpaces = "My Spaces";
  static const String noSpaces = "You haven't joined any spaces yet";
  static const String account = "Account";
  static const String signOut = "Sign out";
  static const String roleOwner = "Owner";
  static const String roleAdmin = "Admin";
  static const String roleMember = "Member";
  static const String rolePending = "Pending";

  // Home
  static const String channels = "Channels";
  static const String directMessages = "Direct Messages";
  static const String newItem = "New";
  static const String switchSpace = "Switch space";
  static const String unread = "unread";
  static const String waitingForAdmin = "Waiting for an admin";
  static const String joinWithCode = "Join with code";
  static const String newSpace = "New space";
  static const String spaces = "Spaces";
  static const String noSpaceYet = "No space to open yet";
  static const String noSpaceYetBody =
      "Join a space with an invite code from its admin, or start your own.";
  static const String waitingForApproval = "Waiting for approval";

  // New space
  static const String spaceName = "Space name";
  static const String spaceType = "Type";
  static const String organization = "Organization";
  static const String organizationHint = "A clinic, shop or team at work";
  static const String community = "Community";
  static const String communityHint = "Residents, a club or a group";
  static const String workEmailDomain = "Work email domain";
  static const String optional = "(optional)";
  static const String workEmailDomainHelp =
      "Anyone else can still join, but their request is flagged so you can check before verifying.";
  static const String createSpace = "Create space";
  static const String pleaseEnterSpaceName = "Please enter a space name";
  static const String spaceNameTooShort = "Space name is too short";
  static const String enterValidDomain = "Enter a domain like example.com";

  // Join a space
  static const String joinSpace = "Join a space";
  static const String joinSpaceIntro =
      "Enter the invite code a space admin shared with you. Each code works for one person.";
  static const String inviteCode = "Invite code";
  static const String youreInvitedTo = "You're invited to";
  static const String invitedBy = "Invited by";
  static const String codeExpires = "Code expires";
  static const String noteForAdmins = "Note for the admins";
  static const String joinFooter =
      "An admin checks every request. You'll see the space once they verify you.";
  static const String askToJoin = "Ask to join";

  // Request sent
  static const String requestSent = "Request sent";
  static const String requestSentBody =
      "admins will review it. You'll see the update here as soon as you're verified.";
  static const String yourNote = "Your note";
  static const String inviteAccepted = "Invite code accepted";
  static const String justNow = "Just now";
  static const String usuallyWithinADay = "Usually within a day";
  static const String accessToChannels = "Access to channels and people";
  static const String done = "Done";
  static const String joinAnotherSpace = "Join another space";
  static const String youreOwner = "You're the owner";
  static const String youreAdmin = "You're an admin";
  static const String youreMember = "You're a member";

  // You're in
  static const String youreIn = "You're in";
  static const String youreInBody =
      ". You can now see its channels and message its members.";
  static const String startHere = "Start here";
  static const String generalHint = "Everyone in the space";
  static const String announcementsHint = "Admins post here, everyone reads";
  static const String openGeneral = "Open #general";
  static const String seeAllChannels = "See all channels";

  // Members
  static const String members = "Members";
  static const String verified = "verified";
  static const String invite = "Invite";
  static const String requests = "Requests";
  static const String waitingForVerification = "Waiting for verification";
  static const String noRequests = "No one is waiting to be verified";
  static const String ownersAndAdmins = "Owners & admins";
  static const String youTag = "(you)";
  static const String asked = "Asked";
  static const String emailOutside = "Email outside";
  static const String noNoteAdded = "No note added";
  static const String decline = "Decline";
  static const String verify = "Verify";
  static const String cancel = "Cancel";
  static const String message = "Message";
  static const String makeAdmin = "Make admin";
  static const String removeAdmin = "Remove admin";
  static const String removeFromSpace = "Remove from space";
  static const String remove = "Remove";
  static const String removeMemberFooter =
      "Removing someone signs them out everywhere and takes them out of private channels and DMs. Their messages stay.";

  // Invites
  static const String invites = "Invites";
  static const String singleUseCodes = "single-use codes";
  static const String active = "Active";
  static const String history = "History";
  static const String noActiveInvites = "No active invite codes";
  static const String unused = "Unused";
  static const String used = "Used";
  static const String expired = "Expired";
  static const String revoked = "Revoked";
  static const String revoke = "Revoke";
  static const String newInviteCode = "New invite code";
  static const String label = "Label";
  static const String onlyAdminsSeeIt = "(only admins see it)";
  static const String labelHint = "e.g. Night nurses";
  static const String pleaseEnterLabel =
      "Add a label so you can tell codes apart";
  static const String expiresAfter = "Expires after";
  static const String createCode = "Create code";
  static const String copy = "Copy";
  static const String copied = "Copied";
  static const String shareLink = "Share link";
  // TODO: confirm the public join URL and handle it as a deep link.
  static const String inviteLinkBase = "https://palvo.app/join/";

  // New channel
  static const String newChannel = "New channel";
  static const String create = "Create";
  static const String willBeSavedAs = "Will be saved as";
  static const String channelNameHint = "e.g. front-desk";
  static const String private = "Private";
  static const String privateHint = "Only people you add can see it";
  static const String adminsOnlyPost = "Only admins can post";
  static const String adminsOnlyPostHint = "Members can read. Admins only.";
  static const String addPeople = "Add people";
  static const String searchMembers = "Search members";
  static const String noMatchingMembers = "No matching members";

  // Messages
  static const String messages = "Messages";
  static const String filterConversations = "Filter conversations";
  static const String newMessage = "New message";
  static const String messageDeleted = "Message deleted";
  static const String noMessagesYet = "No messages yet · say hi";
  static const String noConversations = "No conversations yet";
  static const String noConversationsHint =
      "Start a chat with a teammate.\nMessages will show up here.";
  static const String startConversation = "Start a conversation";
  static const String noMatchingConversations = "No conversations match";
  static const String space = "Space";
  static const String noOneToMessage = "No one else is in this space yet";

  // Channel
  static const String publicChannel = "public channel";
  static const String directMessage = "direct message";
  static const String privateChannel = "private channel";
  static const String announcementChannel = "announcements";
  static const String loadingOlder = "Loading older messages…";
  static const String newMessages = "New";
  static const String edited = "(edited)";
  static const String messageWasDeleted = "This message was deleted.";
  static const String sending = "Sending…";
  static const String replies = "replies";
  static const String reply = "reply";
  static const String last = "Last";
  static const String channelInfo = "Channel info";
  static const String send = "Send";
  static const String onlyAdminsCanPostIn = "Only admins can post in";

  // Threads
  static const String thread = "Thread";
  static const String replyInThread = "Reply in thread";
  static const String replyHint = "Reply…";
  static const String follow = "Follow";
  static const String following = "Following";
  static const String followThread = "Follow thread";
  static const String unfollowThread = "Unfollow thread";
  static const String noRepliesYet = "No replies yet. Start the thread below.";
  static const String noThreadsTitle = "No threads yet";
  static const String noThreadsBody =
      "Reply to a message, or long-press it and reply in its thread. Threads you're in show up here, with unread replies first.";
  static const String directMessageTitle = "Direct message";
  static const String allRead = "all read";

  // Actions
  static const String signIn = "Sign in";
  static const String signUp = "Sign Up";
  static const String logout = "Logout";
  static const String submit = "Submit";
  static const String createAccount = "Create an account";
  static const String createAccountButton = "Create account";

  // Auth screen titles & prompts
  static const String welcome = "Welcome to Palvo";
  static const String createYourAccount = "Create your account";
  static const String signInPrompt =
      "Use the email and password for your Palvo account.";
  static const String welcomeBack = "Welcome back";
  static const String forgotPasswordHelp =
      "Forgot your password? Ask a Palvo admin to reset your access.";
  static const String inviteOnlyNotice =
      "Palvo is invite-only right now. Use the email a Palvo admin added, and the setup code they gave you.";
  static const String setupCodeHelp =
      "12 characters. Dashes, spaces and case don't matter. Works once and expires after 7 days.";
  static const String passwordRule = "At least 8 characters";
  static const String signUpPrompt = "Create an account to get started";
  static const String forgotPassword = "Forgot Password?";
  static const String alreadyHaveAccount = "Already have an account?";
  static const String dontHaveAccount = "Don't have an account?";
  static const String newToPalvo = "New to Palvo?";
  static const String wakingUpServer = "Waking up the server…";

  // Form field labels
  static const String name = "Name";
  static const String email = "Email";
  static const String emailAddress = "Email Address";
  static const String password = "Password";
  static const String confirmPassword = "Confirm password";
  static const String setupCode = "Setup code";

  // Form field hints
  static const String enterName = "Enter your name";
  static const String enterEmail = "Enter your email";
  static const String enterPassword = "Enter your password";
  static const String enterSetupCode = "Enter your setup code";

  // Validation messages
  static const String pleaseEnterName = "Please enter your name";
  static const String nameTooShort = "Name is too short";
  static const String pleaseEnterEmail = "Please enter your email";
  static const String enterValidEmail = "Please enter a valid email";
  static const String pleaseEnterPassword = "Please enter your password";
  static const String passwordTooShort =
      "Password must be at least 8 characters";
  static const String passwordWeak = "Use letters and at least one number";
  static const String pleaseConfirmPassword = "Please confirm password";
  static const String passwordsDoNotMatch = "Passwords do not match";
  static const String pleaseEnterSetupCode = "Please enter your setup code";
  static const String invalidSetupCode = "Setup code must be 12 characters";

  // Wide (web/desktop) layout sidebar.
  static const String accountMenuFor = "Account menu for";
  static const String manage = "Manage";
  static const String invitePeople = "Invite people";
  static const String showAll = "Show all";
  static const String noChannelsYet = "No channels yet";
  static const String noChannelsYetBody =
      "Create a channel from the sidebar to start talking.";
  static const String tryAgain = "Try again";
}
