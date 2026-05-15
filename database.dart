import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethods {
  Future addUserDetails(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .doc(id)
        .set(userInfoMap)
        .catchError((e) {
          print("Error adding user: ${e.toString()}");
        });
  }

  Future<QuerySnapshot> getUserDetails(String email) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .where("Email", isEqualTo: email)
        .get();
  }

  Future addPost(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection("Posts")
        .doc(id)
        .set(userInfoMap)
        .catchError((e) {
          print("Error adding post: ${e.toString()}");
        });
  }

  // FIXED: If your manual posts don't have a 'time' field, remove the .orderBy line
  Future<Stream<QuerySnapshot>> getPosts() async {
    return FirebaseFirestore.instance
        .collection("Posts")
        // .orderBy("time", descending: true) // Commented out to prevent crashes with manual data
        .snapshots();
  }

  // FIXED: Added Toggle Logic so clicking the heart twice removes the like
  Future addLike(String id, String userid) async {
    DocumentReference postRef = FirebaseFirestore.instance.collection("Posts").doc(id);
    DocumentSnapshot doc = await postRef.get();
    
    if (doc.exists) {
      List likes = doc.get("Like") ?? [];
      if (likes.contains(userid)) {
        // User already liked, so remove it (Unlike)
        return await postRef.update({
          "Like": FieldValue.arrayRemove([userid]),
        });
      } else {
        // User hasn't liked, so add it (Like)
        return await postRef.update({
          "Like": FieldValue.arrayUnion([userid]),
        });
      }
    }
  }

  Future addComment(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection("Posts")
        .doc(id)
        .collection("comment")
        .add(userInfoMap)
        .catchError((e) {
          print("Error adding comment: ${e.toString()}");
        });
  }

  // FIXED: Removed orderBy('time') unless you manually add a time field to every comment
  Future<Stream<QuerySnapshot>> getComments(String id) async {
    return FirebaseFirestore.instance
        .collection("Posts")
        .doc(id)
        .collection("comment")
        .snapshots();
  }

  Future<Stream<QuerySnapshot>> getPostsPlace(String place) async {
    return FirebaseFirestore.instance
        .collection("Posts")
        .where("place", isEqualTo: place)
        .orderBy("time", descending: true)
        .snapshots();
  }

  Future<QuerySnapshot<Map<String, dynamic>>> search(String updatedname) async {
    return await FirebaseFirestore.instance
        .collection("Location")
        .where("SearchKey", isEqualTo: updatedname.substring(0, 1).toUpperCase())
        .get();
  }

  // Add a post with a server-side timestamp
  Future addPostWithTimestamp(Map<String, dynamic> userInfoMap, String id) async {
    // We inject the server timestamp here so you don't have to manually pass it from the UI
    userInfoMap["time"] = FieldValue.serverTimestamp(); 
    
    return await FirebaseFirestore.instance
        .collection("Posts")
        .doc(id)
        .set(userInfoMap)
        .catchError((e) {
          print("Error adding post: ${e.toString()}");
        });
  }
}