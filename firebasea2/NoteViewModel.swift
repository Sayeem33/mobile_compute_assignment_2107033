//
//  NoteViewModel.swift
//  firebasetest
//
//  Created by macos on 1/2/26.
//

import Foundation
import FirebaseFirestore
import FirebaseFirestoreSwift
import FirebaseAuth

struct Note: Identifiable, Codable {
    @DocumentID var id: String?
    var uid: String
    var title: String
    var content: String
}

class FirestoreManager: ObservableObject {
    
    private var db = Firestore.firestore()
    @Published var notes = [Note]()
    
    // Get current user UID safely
    private var currentUID: String? {
        Auth.auth().currentUser?.uid
    }
    
    // MARK: - Create Note
    func addNote(title: String, content: String) {
        guard let uid = currentUID else {
            print("No authenticated user.")
            return
        }
        
        let newNote = Note(uid: uid, title: title, content: content)
        
        do {
            try db.collection("notes").addDocument(from: newNote)
        } catch {
            print("Error adding document: \(error)")
        }
    }
    
    // MARK: - Read Notes
    func getNotes() {
        guard let uid = currentUID else {
            print("No authenticated user.")
            return
        }
        
        db.collection("notes")
            .whereField("uid", isEqualTo: uid)
            .order(by: "title")
            .addSnapshotListener { snapshot, error in
                
                if let error = error {
                    print("Error getting notes: \(error)")
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                self.notes = documents.compactMap { document in
                    try? document.data(as: Note.self)
                }
            }
    }
    
    // MARK: - Update Note
    func updateNote(note: Note) {
        guard let noteID = note.id else { return }
        
        do {
            try db.collection("notes")
                .document(noteID)
                .setData(from: note)
        } catch {
            print("Error updating note: \(error)")
        }
    }
    
    // MARK: - Delete Note
    func deleteNote(note: Note) {
        guard let noteID = note.id else { return }
        
        db.collection("notes")
            .document(noteID)
            .delete { error in
                if let error = error {
                    print("Error deleting note: \(error)")
                }
            }
    }
}
