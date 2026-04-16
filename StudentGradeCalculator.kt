import java.io.File

// ── Interface (defines what a gradable item can do) ──
interface Gradable {
    fun calculateGrade(): String
}

// ── Abstract class (base for any person) ──
abstract class Person(val name: String) {
    abstract fun display(): String
}

// ── Student class: extends Person, implements Gradable ──
data class Student(
    val studentName: String,
    val score: Int?
) : Person(studentName), Gradable {

    override fun calculateGrade(): String = when {
        score == null -> "N/A"
        score < 0 || score > 100 -> "Invalid"
        score >= 90 -> "A"
        score >= 80 -> "B"
        score >= 70 -> "C"
        score >= 60 -> "D"
        else -> "F"
    }

    override fun display(): String {
        val scoreText = score?.toString() ?: "N/A"
        return "$name | Score: $scoreText | Grade: ${calculateGrade()}"
    }
}

// ── Higher-order function (takes a lambda) ──
fun processStudents(students: List<Student>, action: (Student) -> Unit) {
    students.forEach { action(it) }
}

// ── Read students from a CSV file ──
fun readStudentsFromFile(filePath: String): List<Student> {
    val students = mutableListOf<Student>()
    val file = File(filePath)
    
    if (!file.exists()) {
        println("File not found: $filePath")
        return students
    }
    
    file.readLines().drop(1).forEach { line ->
        val parts = line.split(",")
        if (parts.size >= 2) {
            val name = parts[0].trim()
            val scoreStr = parts[1].trim()
            val score = scoreStr.toIntOrNull()
            students.add(Student(name, score))
        }
    }
    return students
}

// ── Write students with grades to a CSV file ──
fun writeStudentsToFile(students: List<Student>, filePath: String) {
    val lines = mutableListOf<String>()
    lines.add("Name,Score,Grade")
    
    students.forEach { student ->
        val scoreStr = student.score?.toString() ?: "N/A"
        lines.add("${student.name},$scoreStr,${student.calculateGrade()}")
    }
    
    File(filePath).writeText(lines.joinToString("\n"))
    println("Output written to: $filePath")
}

// ── Create a sample input CSV file for testing ──
fun createSampleInput(filePath: String) {
    val lines = mutableListOf<String>()
    lines.add("Name,Score")
    
    val sampleData = listOf("Alice" to 95, "Bob" to 82, "Charlie" to 67, "Diana" to 45, "Eve" to 73, "Frank" to 91)
    sampleData.forEach { (name, score) ->
        lines.add("$name,$score")
    }
    
    File(filePath).writeText(lines.joinToString("\n"))
    println("Sample input file created: $filePath")
}

// ── Main ──
fun main() {
    println("=== Student Grade Calculator ===\n")

    // Ask user for the input file path
    print("Enter the full path to the CSV file (e.g. /Users/You/scores.csv): ")
    val inputPath = readLine()?.trim()?.trim('"') ?: return println("No path entered.")

    val inputFile = File(inputPath)
    if (!inputFile.exists()) return println("File not found: $inputPath")
    if (!inputFile.name.endsWith(".csv")) return println("Please provide a .csv file.")

    // Build output path in the same folder as the input file
    val outputFile = File(inputFile.parent, inputFile.nameWithoutExtension + "_graded.csv")

    // Read students from CSV
    val students = readStudentsFromFile(inputFile.absolutePath)

    // Display all students using higher-order function + lambda
    println("\nAll Students:")
    processStudents(students) { println("  ${it.display()}") }

    // Filter & map using lambdas (from class slides)
    val passingStudents = students.filter { (it.score ?: 0) >= 60 }
    val failingStudents = students.filter { (it.score ?: 0) < 60 }

    println("\nPassing Students:")
    passingStudents.map { it.name }.forEach { println("  $it") }

    println("\nFailing Students:")
    failingStudents.map { it.name }.forEach { println("  $it") }

    // Write results to output CSV file
    println()
    writeStudentsToFile(students, outputFile.absolutePath)

    println("\nDone! Open '${outputFile.absolutePath}' to see the grades.")
}
