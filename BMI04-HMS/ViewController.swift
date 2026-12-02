import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak var txtHeight: UITextField!
    @IBOutlet weak var txtWeight: UITextField!
    @IBOutlet weak var lblResult: UILabel!
    
    @IBOutlet weak var genderSegment: UISegmentedControl!
    @IBOutlet weak var imgBmi: UIImageView!
    @IBOutlet weak var commentLabel: UILabel!
    
    @IBAction func calcBmi(_ sender: UIButton) {
        let heightText = txtHeight.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let weightText = txtWeight.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard !heightText.isEmpty, !weightText.isEmpty else {
            showInputError("키와 체중을 입력하세요.", comment: "키와 체중을 먼저 입력해 주세요.")
            return
        }

        guard let height = Double(heightText), height.isFinite, height > 0,
              let weight = Double(weightText), weight.isFinite, weight > 0,
              let bmi = calculateBmi(height: height, weight: weight) else {
            showInputError("양수인 키와 체중을 입력해 주세요.", comment: "키(cm)와 체중(kg)을 확인해 주세요.")
            return
        }

        let shortenedBmi = String(format: "%.1f", bmi)

        let isMale = (genderSegment.selectedSegmentIndex == 0)
        let gender = isMale ? "남성" : "여성"

        // BMI 판정 기준은 학습용 예시이며 의료적 판단을 대체하지 않습니다.
        let range = normalRange(forMale: isMale)
        let feedback = bmiFeedback(for: bmi, normalRange: range)

        let normalMinText = String(format: "%.1f", range.min)
        let normalMaxText = String(format: "%.1f", range.max)

        lblResult.numberOfLines = 2
        lblResult.backgroundColor = feedback.color
        lblResult.textColor = .white
        lblResult.clipsToBounds = true
        lblResult.layer.cornerRadius = 10

        lblResult.text = "\(gender) / BMI: \(shortenedBmi) (\(feedback.body)) / 정상: \(normalMinText)~\(normalMaxText)"

        commentLabel.text = feedback.comment

        imgBmi.layer.borderWidth = 4
        imgBmi.layer.borderColor = feedback.borderColor
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        lblResult.text = "성별을 선택하고 BMI 계산 버튼을 눌러 보세요."
        lblResult.numberOfLines = 2
        lblResult.textColor = .white
        lblResult.backgroundColor = .systemGreen
        lblResult.clipsToBounds = true
        lblResult.layer.cornerRadius = 10
        
        txtHeight.placeholder = "예: 160"
        txtWeight.placeholder = "예: 60"
        
        genderSegment.selectedSegmentIndex = 0
        
        commentLabel.text = ""
        commentLabel.numberOfLines = 0
        commentLabel.lineBreakMode = .byWordWrapping
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        imgBmi.layer.cornerRadius = imgBmi.bounds.width / 2
        imgBmi.clipsToBounds = true
    }

    private func showInputError(_ message: String, comment: String) {
        lblResult.textColor = .systemRed
        lblResult.backgroundColor = .clear
        lblResult.numberOfLines = 2
        lblResult.text = message
        commentLabel.text = comment
        imgBmi.layer.borderWidth = 0
        imgBmi.layer.borderColor = nil
    }

    private func calculateBmi(height: Double, weight: Double) -> Double? {
        let meters = height / 100
        let squaredMeters = meters * meters
        guard squaredMeters.isFinite, squaredMeters > 0 else { return nil }
        let bmi = weight / squaredMeters
        return bmi.isFinite && bmi > 0 ? bmi : nil
    }

    private func normalRange(forMale isMale: Bool) -> (min: Double, max: Double) {
        isMale ? (20.0, 25.0) : (18.0, 23.0)
    }

    private func bmiFeedback(
        for bmi: Double,
        normalRange: (min: Double, max: Double)
    ) -> (body: String, color: UIColor, borderColor: CGColor, comment: String) {
        if bmi < normalRange.min {
            return (
                body: "저체중",
                color: .systemTeal,
                borderColor: UIColor.systemBlue.cgColor,
                comment: "예시 기준상 저체중 범위에 해당합니다.\n식사를 규칙적으로 하고 근력 운동을 늘려 보세요."
            )
        } else if bmi <= normalRange.max {
            return (
                body: "정상",
                color: .systemGreen,
                borderColor: UIColor.systemGreen.cgColor,
                comment: "예시 기준상 정상 범위입니다.\n지금과 같은 식습관과 운동 습관을 유지하면 좋겠습니다."
            )
        } else if bmi <= normalRange.max + 3.0 {
            return (
                body: "과체중",
                color: .systemOrange,
                borderColor: UIColor.systemOrange.cgColor,
                comment: "예시 기준상 과체중 범위에 가깝습니다.\n가벼운 유산소 운동과 간단한 식단 조절을 시도해 보세요."
            )
        } else {
            return (
                body: "비만",
                color: .systemRed,
                borderColor: UIColor.systemRed.cgColor,
                comment: "예시 기준상 비만 범위에 해당합니다.\n식습관 조절과 정기적인 운동, 전문가 상담을 권장합니다."
            )
        }
    }
}
