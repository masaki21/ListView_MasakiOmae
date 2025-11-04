//
//  ContentView.swift
//  ListView
//
//  Created by MAC on 2/11/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        FirstView()
//        SecondView()
    }
}

struct FirstView: View {
    // "TasksData"というキーでUserDefaultsに保存されたものを監視
    @AppStorage("TasksData") private var tasksData = Data()
    
    // タスクを入れておくための配列
    @State var tasksArray: [Task] = []
    
    // 画面生成時にtasksDataをデコードした値をtasksArrayに入れる
    init() {
        if let decodedTasks = try? JSONDecoder().decode([Task].self, from: tasksData) {
            _tasksArray = State(initialValue: decodedTasks)
            print(tasksArray)
        }
    }
    
    var body: some View {
        NavigationStack {
            
            // "Add New Task"の文字をタップするとSecondViewへ遷移するようにリンクを設定
            NavigationLink {
                SecondView(tasksArray: $tasksArray)
                    .navigationTitle(Text("Add Task"))
            } label: {
                Text("Add New Task")
                    .font(.system(size: 20, weight: .bold))
                    .padding()
                    .tint(.green)
                
            }

            
            
            List {
//                tasksArrayの中身をリストに表示
                ForEach(tasksArray) { task in Text(task.taskItem)
                }
                
                .onDelete {
                    offsets in
                    self.tasksArray.remove(atOffsets: offsets)
                    persistTasks()
                }
                
                .onMove { from, to in
                    // リストの並び替え時の処理を設定
                    replaceRow(from, to)
                }
            }
            
            //ナビゲーションバーに編集ボタンを追加
            .toolbar(content: {
                EditButton()
            })
            
            
            .navigationTitle("Task List")
        }
        .padding()
    }
    // 並び替え処理と並び替え後の保存
    func replaceRow(_ from: IndexSet, _ to: Int){
        tasksArray.move(fromOffsets: from, toOffset: to) // 配列内での並び替え
        if let encodedArray = try? JSONEncoder().encode(tasksArray){
            tasksData = encodedArray // エンコードできたらAppStorageに渡す(保存・更新)
        }
    }
    
    // 並び替え処理と並び替え後の保存
    func persistTasks(){
        if let encodedArray = try? JSONEncoder().encode(tasksArray){
            tasksData = encodedArray // エンコードできたらAppStorageに渡す(保存・更新)
        }
    }
    
    
}



//タスク追加画面の構造体です
struct SecondView: View {
    //１つ前の画面に戻るための変数dismissを定義
    @Environment(\.dismiss) private var dismiss
//    テキストフィールドに入力された文字を格納する半数
    @State private var task: String = ""
//    タスクの配列
    @Binding var tasksArray: [Task]
    
    var body: some View {
//        タスクを入力するフィールド
        TextField("Enter your task", text: $task)
            .textFieldStyle(.roundedBorder)
            .padding()
//        タスク追加ボタン
        Button{
            addTask(newTask: task) // 入力されたタスクの保存
            task = "" // テキストフィールドを初期化
            print(tasksArray) // tasksArrayの中身をコンソールに出力
            
        } label: {
            Text("ADD")
        }
        .buttonStyle(.borderedProminent)
        .tint(.green)
        .padding()
        
        Spacer()
    }
//    タスク追加の関数
    func addTask(newTask: String) {
        //テキストフィールドが空白ではない時だけ処理
        if !newTask.isEmpty {
            
            let task = Task(taskItem: newTask) //Taskをインスタンス化
            var array = tasksArray //一時的な配列arrayにtasksArrayを渡す
            array.append(task) //taskを配列arrayに追加
            
            //エンコードがうまくいったらUserDefaultsに保存
            if let encodedData = try? JSONEncoder().encode(array) {
                UserDefaults.standard.setValue(encodedData, forKey: "TasksData") //保存処理
                tasksArray = array //最新のTasksの配列にtasksArrayに反映
                dismiss() // １つ前の画面に戻る
            }
        }
    }
}

//#Preview ("Second View"){
//    SecondView()
//}

#Preview ("First View"){
    FirstView()
}


#Preview {
    ContentView()
}
