//
//  BTC.swift
//  test_tcp2
//
//  Created by Student2 on 12.12.24.
//

import UIKit
import Foundation
import DGCharts
import CoreML
import Charts


class BTCView: UIViewController, ChartViewDelegate{
    var tmpEnt : Double = 0.0
    var barChartView: BarChartView!
   var localEntries: [BarChartDataEntry] = []
    var predictEntries: [BarChartDataEntry] = []
    var coin : String = ""
    let nameL2 = UILabel()
    let nameL3 = UILabel()
    @MainActor
    var model: FinalMod!//-MyTabularRegressor_1_copy!  // The model instance
    
    var sliderVal: Double = 00.0

    ///
    weak var axisFormatDelegate: AxisValueFormatter?
    var months: [String]!
    ///
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        // Init BarChartView
        barChartView = BarChartView()
        barChartView.frame = CGRect(x: 50, y: 95, width: self.view.frame.size.width - 100, height: 500)
        barChartView.backgroundColor = .white
        //barChartView.fitBars = true
        barChartView.pinchZoomEnabled = true
        barChartView.doubleTapToZoomEnabled = false
        barChartView.animate(yAxisDuration: 0.5)
        barChartView.backgroundColor = .white // cyan// test
        barChartView.xAxis.labelFont = UIFont.systemFont(ofSize: 16)
        barChartView.leftAxis.labelFont = UIFont.systemFont(ofSize: 16)
        
        view.addSubview(barChartView)
        let button = UIButton()
        button.frame = CGRect(x: view.center.x-125, y: view.center.y, width: 250, height: 50)
        button.setTitle("PREDICT", for: .normal)
        button.addTarget(self, action: #selector(predict), for: .touchDown)
        button.backgroundColor = .systemMint
        button.alpha = 0.0
        view.addSubview(button)
        
        let nameL1 = UILabel()
        
        let dateV = UILabel()
        let slider = UISlider()
        slider.value = 1.0
        //slider.isContinuous = true
        slider.maximumValue = 720.0
        slider.minimumValue = 1.0
        slider.frame = CGRect(x: view.center.x-125, y: view.center.y + 100, width: 250, height: 50)
        slider.backgroundColor = .systemCyan
        slider.alpha = 0.0
        slider.addAction(UIAction { action in
            self.sliderVal = Double(Int(slider.value))
            dateV.text = String(self.sliderVal)
        }, for: .valueChanged)

                         
        view.addSubview(slider)
        
        nameL1.text = "RANGE"
        nameL1.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        nameL1.textAlignment = .right
        nameL1.frame = CGRect(x: view.center.x-355, y: view.center.y + 100, width: 150, height: 50)
        
        
        nameL2.text = ""
        nameL2.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        nameL2.textAlignment = .center
        nameL2.frame = CGRect(x: view.center.x-200, y: view.center.y + 355, width: 400, height: 50)
        nameL2.backgroundColor = .systemMint
        
        nameL3.text = ""
        nameL3.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        nameL3.textAlignment = .center
        nameL3.frame = CGRect(x: view.center.x-200, y: view.center.y + 455, width: 400, height: 50)
        nameL3.backgroundColor = .systemMint
        
        
        dateV.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        dateV.textAlignment = .right
        dateV.frame = CGRect(x: view.center.x+125, y: view.center.y + 100, width: 150, height: 50)
        
        view.addSubview(dateV)
        view.addSubview(nameL1)
        view.addSubview(nameL2)
        view.addSubview(nameL3)
        
        
        animate(_par1: nameL3)
        animate(_par1: nameL2)
        animate(_par1: nameL1)
        animate(_par1: dateV)
        animate(_par1: slider)
        animate(_par1: button)
        
      
               // Load Model
        guard let loadedModel = try? FinalMod(configuration: MLModelConfiguration()) else {
                print("Error loading model")
                return
            }
            
         
            self.model = loadedModel
        
   
        setData()
    }
    
    func  animate(_par1 : UIView){
        
        UIView.animate(withDuration: 0.55, animations: {_par1.alpha = 1.0
            _par1.transform = CGAffineTransform(scaleX: 1.25 , y: 1.25)})
    }
    
    @objc func predict() {
        
        if localEntries.isEmpty{
            print("ERROR 404 - COULD NOT CONNECT TO SERVER")
            return
        }
        var val0 = localEntries[localEntries.endIndex - 1]
        var lastval : Double = tmpEnt
                
        var cct = 1.0
        var init_per : Double = 0.0
        init_per = ((val0.y / localEntries[localEntries.endIndex - 2].y)*100) - 100
        
        var sDate = Date()
        var weekInt = 0
        var cal = Calendar.current
        var dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE"
        
        for i in 0..<Int(sliderVal){
           
            var monthInt =  cal.component(.month, from: sDate)
            var dayInt = cal.component(.day, from: sDate)
            var weekday  = dateFormatter.string(from: sDate)
            var weekOfMonth = cal.component(.weekOfMonth, from: sDate)
            
            
            var t0 = 0.0
            do {
                
                switch(weekday){
                case "Monday":
                    weekInt = 01
                case "Wednesday":
                    weekInt = 02
                case "Tuesday":
                    weekInt = 03
                case "Thursday":
                    weekInt = 04
                case "Friday":
                    weekInt = 05
                    
                case "Saturday":
                    weekInt = 06
                    
                default:
                    weekInt = 07
                }
                
              
                // Make prediction using the model
                let output = try model.prediction(month: Int64(monthInt), weekday: Int64(weekInt), week_of_month: Int64(weekOfMonth), percentage_1: init_per )
                lastval = lastval / 100
                t0 = lastval * (100+output.percentage_0)
                lastval = (t0)
                init_per = output.percentage_0
            
                weekInt += 01
                if weekInt == 08{
                    weekOfMonth += 1
                    weekInt = 0
                }
                
                
                var newdate : Date = Calendar.current.date(byAdding: .day, value: 1, to: sDate)!
                sDate = newdate
                
            } catch {
                print("Error making prediction: \(error)")
            }
 
            predictEntries.append(BarChartDataEntry(x: Double(val0.x + cct), y: t0))
            cct += 1.0
        }
        setData()
      }
    
    
    func pushData(_newEntries : Array<Array<Double>>, _coin : String){
    
        self.coin = _coin
      var tmp = 0.0
        for i in _newEntries{
           // predictEntries.append(BarChartDataEntry(x: i[0], y: i[1]*1.98))
            localEntries.append(BarChartDataEntry(x: i[0], y: i[1]))
            tmp = Double(i[1])
        }
        tmpEnt = tmp
        viewDidLoad()
    }
    

    @objc
    var valueFormatter1: (any AxisValueFormatter)? {  return XAxisValueFormatter() }
    
    
    class XAxisValueFormatter: NSObject, AxisValueFormatter {
     
        func stringForValue(_ value: Double, axis: AxisBase?) -> String {
            
            // Convert the timestamp to a Date
            let date = Date(timeIntervalSince1970: value * 100000) //100000
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd - MM - yyyy"  
            let formattedDate = dateFormatter.string(from: date)
         
            return formattedDate
        }
    }
    
    
    func setData() {
    
        let entries = localEntries//[
        let pred = predictEntries
        
        //dataset with entries
        let dataSet = BarChartDataSet(entries: entries, label: coin)
        dataSet.colors = [UIColor.blue]
        dataSet.valueColors = [UIColor.black]
        
        //predictor
        let predSet = BarChartDataSet(entries: pred, label: "Regression")
        predSet.colors = [UIColor.red]
        predSet.valueColors = [UIColor.black]
    
        let data =  BarChartData(arrayLiteral: predSet, dataSet)
        
        barChartView.data = data
        
        barChartView.chartDescription.text = ""
        barChartView.highlightPerTapEnabled = true
        barChartView.xAxis.labelPosition = .bottom
        barChartView.xAxis.drawGridLinesEnabled = true
        barChartView.leftAxis.axisMinimum = 0
        barChartView.rightAxis.enabled = false
        barChartView.xAxis.valueFormatter = valueFormatter1
        barChartView.legend.enabled = true
        barChartView.legend.font = UIFont.systemFont(ofSize: 32)
        barChartView.delegate = self
        
        
    }
                         
    func chartValueSelected(_ chartView: ChartViewBase, entry: ChartDataEntry, highlight: Highlight) {
        var s0 = ""
        s0.append(" ")
        let date = Date(timeIntervalSince1970: entry.x * 100000)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd - MM - yyyy"
        let formattedDate = dateFormatter.string(from: date)
        
        if entry.y < 1.0{
            s0.append(String(format:  "%.6f", (entry.y*10000000).rounded()/10000000))
        }else{
            s0.append(String(format:  "%.2f", (entry.y*10000000).rounded()/10000000))
        }
        s0.append(" EUR")
        nameL3.text = formattedDate
        nameL2.text = s0
        
       }
}

