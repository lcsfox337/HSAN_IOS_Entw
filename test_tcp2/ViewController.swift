//
//  ViewController.swift
//  test_tcp2
//
//  Created by Student Lukas Lindner on 26.11.24.
//

import UIKit
import Foundation
import SwiftUI
import CoreML
import DGCharts

class ViewController: UIViewController {
    
    @IBOutlet weak var VCoinStack: UIStackView!
    var model: ML_BTC!//-MyTabularRegressor_1_copy!  // The model instance
    @IBOutlet weak var scrollView: UIScrollView!
   
    @IBOutlet weak var debugB: UIButton!
    struct CryptoData: Codable {
        let date: String
        let open: Double
        let high: Double
        let low: Double
        let close: Double
        let volume: Double
    }
    
    @IBOutlet weak var BTC: UIStackView!
    
    
    @IBOutlet weak var coinSearchText: UITextField!
    
    var bttnArray : Array<String>!
    var matchArray : Array<String>!
    var pngArray : Array<Data>! = []
    
    
    @IBAction func debugButton1(_ sender: Any) { //now the search button
        
        // Remove Everything
        for view in VCoinStack.arrangedSubviews {
        
            view.removeFromSuperview()
        }
        var s : String!
        s =  coinSearchText.text!.lowercased()
        
        var tmpCnt = 0
        var clearArray : Array<String> = []
        for n in bttnArray{
            var tmpArr : Array<Int> = []
            let n = n.replacingOccurrences(of: "\"", with: "").replacingOccurrences(of: "]", with: "").replacingOccurrences(of: "[", with: "")
            if (n.lowercased().hasPrefix(s) || s.hasPrefix(n.lowercased())){
                
                    var found : String!
                    found = n
    
                matchArray = []
                    matchArray.append(found)
                tmpArr.append(tmpCnt)
                if s == Optional(""){
                    clearArray.append(found)
                }else{
                    createButtons(coins: matchArray,  searchArr: tmpArr)
                }
            
            }
            tmpCnt += 1
            }
        
        createButtons(coins: clearArray,  searchArr: [])
    }



    override func viewDidLoad(){
        scrollView.contentSize.width = 0;
   
        fetchStringFromServer()
        Task {
            bttnArray = await fetchButtons() //REMEMBER!!!
            for n in bttnArray{
                
                
             var tmp00 =   await fetchPNG(coin: n)
                pngArray.append(tmp00)
                
            }
         
            createButtons(coins: bttnArray, searchArr: [])
        }
     
        super.viewDidLoad()
        guard let loadedModel = try? ML_BTC(configuration: MLModelConfiguration()) else {
            print("Error loading model")
            return
        }
        
       
        self.model = loadedModel
  

    }
    // Fetch DATa from server  -- DEBUG
    func fetchStringFromServer() {
        let urlString = "http://37.27.214.147:222/get-string"
        guard let url = URL(string: urlString) else {
            print("Invalid URL")
            return
        }
        
        let session = URLSession.shared
        let task = session.dataTask(with: url) { (data, response, error) in
            if let error = error {
                print("Error: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else {
                print("No data received")
                return
            }
            
            do {
                let jsonResponse = try JSONDecoder().decode([CryptoData].self, from: data)
                // print(jsonResponse) // For debugging
                
                if let firstItem = jsonResponse.first {
                    print(firstItem.date)
                    print(firstItem.high)
                    DispatchQueue.main.async {
                        //self.labeltest.text = "Price: \(firstItem.volume)" // Update UI with price
                    }
                }
                
                
            } catch {
            
                
                
                print(String(describing: error))
            }
        }
        
      
        task.resume()
        
    }
    func fetchButtons() async -> [String] {
        let urlString = "http://37.27.214.147:222/get-buttons"
        guard let url = URL(string: urlString) else {
            print("Invalid URL")
            return ["ERROR 404"]
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let responseString = String(data: data, encoding: .utf8) {
                let bttnArray = responseString
                    .replacingOccurrences(of: ".json", with: "")
                    .components(separatedBy: ",")
                return bttnArray
            } else {
                return ["ERROR 404"]
            }
        } catch {
            print("Error fetching buttons: \(error)")
            return ["ERROR 404"]
        }
    }
    
    func fetchData(coin : String) async -> [CryptoData]? {
        let err404 : [CryptoData] = [CryptoData(date: "ERROR 404", open: 1.0, high: 1.0, low: 1.0, close: 1.0, volume: 1.0)]
        let urlString = "http://37.27.214.147:222/get-data"
        guard let url = URL(string: urlString) else {
            print("Invalid URL")
            return err404
        }
        
        var request = URLRequest(url: url)
        do{
           
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(coin)
        }catch{
            print("Error fetching data: \(error)")
            return err404
        }
    
        
        do {
           
            let (data, _) = try await URLSession.shared.data(for: request)
            if let responseString = String(data: data, encoding: .utf8) {
                print(responseString)

                    let jsonResponse = try JSONDecoder().decode([CryptoData].self, from: data)
                    // print(jsonResponse) // For debugging
                    
                    if let firstItem = jsonResponse.first {
                        print(firstItem.date)
                        print(firstItem.volume)
                        
                      //  DispatchQueue.main.async {
                  //      }
                    }
                    
                return jsonResponse
            } else {
                return err404
            }
        } catch {
            print("Error fetching buttons: \(error)")
            return err404
        }
    }
    
    func fetchPNG(coin: String) async -> Data {
        var coin1 = coin.replacingOccurrences(of: "\"", with: "").replacingOccurrences(of: "]", with: "").replacingOccurrences(of: "[", with: "")
        guard let url = URL(string: "http://37.27.214.147:222/icons/\(coin1).png") else {
            return Data()
        }
        
        do{
            let (data, response) = try await URLSession.shared.data(from: url)
            return data
        }catch{
            return Data()
        }
       
        
        
        
    }
        
  
    func createButtons(coins : Array<String>, searchArr: Array<Int>) {  // searchArr Index numbers of the coin so it assigns the right icon
        
        VCoinStack.translatesAutoresizingMaskIntoConstraints = false
        var cnt = 0 // ??? - remove
        var cnt2 = 0
        for i in coins {
            
         
            var uiImage0 : UIImage = UIImage(named: "crypto_coin_placeholder_64x64")!
            
            do{
            
                if !searchArr.isEmpty{
                    cnt2 = searchArr[0]
                }
        
                guard let uiImage1 = UIImage(data: pngArray[cnt2]) else{
                    
                    throw URLError(.badURL)
                    
                }
                uiImage0 = uiImage1
               
            }catch{
                
                print("WARNING -- icon wildcard")
            
            }
           
           
            cnt2 += 1
            
            var tmpA = ""
       
            let coinView = CoinView(name: i.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "\"", with: "").replacingOccurrences(of: "]", with: "").replacingOccurrences(of: "[", with: ""), adress: String(tmpA), flow: 3, img: uiImage0){
                
                self.onTapButton(_coin: i.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "\"", with: "").replacingOccurrences(of: "]", with: "").replacingOccurrences(of: "[", with: ""))
            }
            
            
            let aBUtton = UIHostingController(rootView: coinView)
            aBUtton.view.frame = CGRect(x: 0, y: CGFloat(cnt * 60), width: 100, height: 0)
            
            
            animate(_par1: aBUtton.view)
            
            
            func  animate(_par1 : UIView){
                
                
                UIView.animate(withDuration: 0.55, animations: {_par1.alpha = 1.0
                    _par1.transform = CGAffineTransform(scaleX: 1.25 , y: 1.25)})
            }
        

           self.addChild(aBUtton)
            VCoinStack.addArrangedSubview(aBUtton.view)
            aBUtton.didMove(toParent: self)
            
            

           let cnt = cnt + 1
        }

    }
    @objc func onTapButton(_coin : String) {
        
        
            Task {
                
                let newViewController = BTCView()
                
                var data_tmp : Array<CryptoData>!
                
                data_tmp = await fetchData(coin: _coin)
                
                
                var _temp : Array<Array<Double>> = []
                
                //  var tpp = 0.0
                
                for n in data_tmp{
                    
                    let formatter = DateFormatter()
                    formatter.dateFormat = "yyyy-MM-dd"
                    
                   
                    if let DoubleDate = formatter.date(from: n.date){
                        let DoubleDate = DoubleDate.timeIntervalSince1970 / 100000
                        
                        let a = [DoubleDate,Double(n.open)]
                        _temp.append(a)
                     
                    }else{
                        print("ajo")
                    }
                }
             
                
                newViewController.pushData(_newEntries: _temp, _coin: _coin)
                newViewController.view.backgroundColor = .white//.white
                navigationController?.pushViewController(newViewController, animated: true)
            }
    
        
        
    }
    
    
    
    
    


     

    

    
    
    
    
 
}

