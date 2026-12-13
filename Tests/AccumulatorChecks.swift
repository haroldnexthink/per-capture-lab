import Foundation

@main struct Checks {
    static func main() throws {
        func check(_ condition: Bool, _ message: String) { precondition(condition, message) }
        var exam = ExamCapture()
        let first = "7 En caso de hombre al agua, acción incorrecta?\na) Alarma.\nb) GPS.\nc) Parar."
        exam.ingest(first)
        check(exam.incompleteNumbers == [7], "Missing d must be incomplete")
        exam.ingest("7 En caso de hombre al agua, acción incorrecta?\nc) Parar.\nd) Flotadores.\n8 Otra pregunta de navegación?\na) Una.")
        check(exam.completeNumbers == [7], "Same numbered statement can recover options")
        check(exam.incompleteNumbers == [8], "Partial next question retained")
        check(exam.missingNumbers.count == 43, "Missing numbers reflect distinct questions")
        let before = exam.questions.count
        exam.ingest(first)
        check(exam.questions.count == before, "Repeated question does not duplicate")
        exam.ingest("9 Pregunta con final recortado?\na) Uno.\nb) Dos.\nc) Tres.\nd) Parte sin terminar")
        check(exam.questions.first { $0.number == 9 }?.complete == false, "Truncated last d is not complete")
        exam.ingest("10 Pregunta en borde de pantalla?\na) Uno.\nb) Dos.\nc) Tres.\nd) Cuatro.", bottomClipped: true)
        check(exam.questions.first { $0.number == 10 }?.complete == false, "Bottom edge must remain unconfirmed")
        exam.ingest("7 En caso de hombre al agua, acción incorrecta?\na) Otra respuesta incompatible.\nb) GPS.\nc) Parar.\nd) Flotadores.")
        check(exam.questions.first { $0.number == 7 }?.conflict == true, "Conflicting options require review")
        exam.ingest("Captura PER\nPrueba local, sin API\n15 Pregunta falsa?\na) Uno.\nb) Dos.\nc) Tres.\nd) Cuatro.")
        check(!exam.questions.contains { $0.number == 15 }, "Own application must not self-ingest")
        let data = try JSONEncoder().encode(exam)
        let restored = try JSONDecoder().decode(ExamCapture.self, from: data)
        check(restored.questions.count == exam.questions.count, "Session survives serialization")
        var orphan = ExamCapture()
        orphan.ingest("c) Fragmento sin número.\nd) Final.")
        check(orphan.questions.isEmpty && orphan.recentTexts.count == 1, "Never guess owner of orphan fragments")
        print("10 accumulator checks passed")
    }
}
