package com.careermind.service;

import com.lowagie.text.*;
import com.lowagie.text.Font;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import org.springframework.stereotype.Service;

import java.awt.Color;
import java.io.ByteArrayOutputStream;

@Service
public class PdfService {

    private static final Font TITLE_FONT = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 26, new Color(37, 99, 235));
    private static final Font SUBTITLE_FONT = FontFactory.getFont(FontFactory.HELVETICA, 16, new Color(75, 85, 99));
    private static final Font HEADER_FONT = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 18, new Color(30, 58, 138));
    private static final Font SUBHEADER_FONT = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 13, new Color(31, 41, 55));
    private static final Font BODY_FONT = FontFactory.getFont(FontFactory.HELVETICA, 11, new Color(75, 85, 99));
    private static final Font CODE_FONT = FontFactory.getFont(FontFactory.COURIER, 9, new Color(17, 24, 39));
    private static final Font FOOTER_FONT = FontFactory.getFont(FontFactory.HELVETICA_OBLIQUE, 9, new Color(153, 153, 153));

    public byte[] generateDsaGuide() {
        try (ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
            Document doc = new Document(PageSize.A4, 50, 50, 50, 50);
            PdfWriter.getInstance(doc, baos);
            doc.open();

            // Cover
            Paragraph title = new Paragraph("DSA Mastery for Interviews", TITLE_FONT);
            title.setAlignment(Element.ALIGN_CENTER);
            title.setSpacingAfter(15);
            doc.add(title);

            Paragraph subtitle = new Paragraph("The Ultimate Data Structures & Algorithms Guide\n\n\n", SUBTITLE_FONT);
            subtitle.setAlignment(Element.ALIGN_CENTER);
            subtitle.setSpacingAfter(40);
            doc.add(subtitle);

            // Intro
            doc.add(new Paragraph("1. Why Learn DSA?", HEADER_FONT));
            Paragraph body1 = new Paragraph(
                    "Data Structures and Algorithms (DSA) are the foundation of computer science. " +
                    "They teach you how to write efficient, optimized code and solve complex problems logically. " +
                    "Mastering DSA is the golden ticket to cracking interviews at top product-based companies like FAANG (Facebook, Amazon, Apple, Netflix, Google).\n\n" +
                    "While frameworks like React or Node.js come and go, the core principles of algorithmic thinking never age.\n\n",
                    BODY_FONT
            );
            body1.setSpacingAfter(20);
            doc.add(body1);

            doc.newPage();

            // Section 2
            doc.add(new Paragraph("2. Arrays & Linked Lists", HEADER_FONT));
            Paragraph body2 = new Paragraph(
                    "An Array is a contiguous block of memory. It provides O(1) time complexity for accessing elements by index but O(n) for insertion and deletion (since elements must be shifted).\n\n" +
                    "A Linked List consists of nodes where each node points to the next. It allows O(1) insertions at the head but O(n) for random access.\n\n",
                    BODY_FONT
            );
            doc.add(body2);

            doc.add(new Paragraph("Interesting Fact:", SUBHEADER_FONT));
            Paragraph fact1 = new Paragraph(
                    "The first linked list was developed in 1955-1956 by Allen Newell, Cliff Shaw, and Herbert A. Simon at RAND Corporation as the primary data structure for their Information Processing Language.\n\n",
                    BODY_FONT
            );
            doc.add(fact1);

            doc.add(new Paragraph("Common Patterns:", SUBHEADER_FONT));
            Paragraph patterns1 = new Paragraph(
                    "- Two Pointers: Fast and Slow pointers (Hare & Tortoise algorithm) to find cycles.\n" +
                    "- Sliding Window: Used to find subarrays or substrings.\n" +
                    "- Dummy Node: Useful in linked list manipulations to avoid edge cases at the head.\n\n",
                    BODY_FONT
            );
            doc.add(patterns1);

            // Code snippet box
            addCodeBox(doc, 
                    "// Reversing a Linked List (Iterative)\n" +
                    "function reverseList(head) {\n" +
                    "  let prev = null;\n" +
                    "  let curr = head;\n" +
                    "  while (curr !== null) {\n" +
                    "    let nextTemp = curr.next;\n" +
                    "    curr.next = prev;\n" +
                    "    prev = curr;\n" +
                    "    curr = nextTemp;\n" +
                    "  }\n" +
                    "  return prev;\n" +
                    "}"
            );

            doc.newPage();

            // Section 3
            doc.add(new Paragraph("3. Trees & Graphs", HEADER_FONT));
            Paragraph body3 = new Paragraph(
                    "Trees are hierarchical data structures. A Binary Tree restricts each node to a maximum of two children. " +
                    "A Binary Search Tree (BST) goes further: the left child is smaller, and the right child is larger than the parent.\n\n" +
                    "Graphs represent networks consisting of vertices (nodes) and edges (connections). They can be directed or undirected, weighted or unweighted.\n\n",
                    BODY_FONT
            );
            doc.add(body3);

            doc.add(new Paragraph("Tree Traversals:", SUBHEADER_FONT));
            Paragraph traversals = new Paragraph(
                    "- Inorder (Left, Root, Right): Gives sorted output in a BST.\n" +
                    "- Preorder (Root, Left, Right): Used to create a copy of the tree.\n" +
                    "- Postorder (Left, Right, Root): Used to delete the tree.\n\n",
                    BODY_FONT
            );
            doc.add(traversals);

            doc.add(new Paragraph("Graph Traversal Algorithms:", SUBHEADER_FONT));
            Paragraph graphAlgos = new Paragraph(
                    "- BFS (Breadth-First Search): Explores level by level using a Queue. Best for finding the shortest path in unweighted graphs.\n" +
                    "- DFS (Depth-First Search): Explores as deep as possible using a Stack/Recursion. Best for detecting cycles.\n\n",
                    BODY_FONT
            );
            doc.add(graphAlgos);

            doc.newPage();

            // Section 4
            doc.add(new Paragraph("4. Sorting & Dynamic Programming", HEADER_FONT));
            Paragraph body4 = new Paragraph(
                    "Sorting algorithms arrange data in a specific order. Understanding sorting is crucial because it significantly optimizes search operations (e.g., Binary Search requires a sorted array).\n\n",
                    BODY_FONT
            );
            doc.add(body4);

            doc.add(new Paragraph("Dynamic Programming (DP):", SUBHEADER_FONT));
            Paragraph dpText = new Paragraph(
                    "DP is a method for solving complex problems by breaking them down into simpler subproblems. It solves each subproblem just once and stores the result (Memoization/Tabulation), avoiding redundant calculations.\n\n",
                    BODY_FONT
            );
            doc.add(dpText);

            doc.add(new Paragraph("Interesting Fact:", SUBHEADER_FONT));
            Paragraph fact2 = new Paragraph(
                    "Richard Bellman invented Dynamic Programming in the 1950s. He chose the word \"Dynamic\" because it sounded impressive to his superiors and couldn't be easily associated with mathematical research, which they frowned upon at the time!\n\n",
                    BODY_FONT
            );
            doc.add(fact2);

            addCodeBox(doc,
                    "// Binary Search (O(log n))\n" +
                    "function binarySearch(arr, target) {\n" +
                    "  let left = 0, right = arr.length - 1;\n" +
                    "  while (left <= right) {\n" +
                    "    let mid = Math.floor((left + right) / 2);\n" +
                    "    if (arr[mid] === target) return mid;\n" +
                    "    if (arr[mid] < target) left = mid + 1;\n" +
                    "    else right = mid - 1;\n" +
                    "  }\n" +
                    "  return -1;\n" +
                    "}"
            );

            doc.newPage();

            // Section 5
            doc.add(new Paragraph("5. Time Complexity (Big-O) & Prep Tips", HEADER_FONT));
            Paragraph body5 = new Paragraph(
                    "Big-O notation is used to describe the performance or complexity of an algorithm relative to the input size (n). It determines the worst-case scenario.\n\n",
                    BODY_FONT
            );
            doc.add(body5);

            doc.add(new Paragraph("Complexity Cheat Sheet:", SUBHEADER_FONT));
            Paragraph cheatSheet = new Paragraph(
                    "- O(1) Constant: Array index lookup, Hash Map lookup.\n" +
                    "- O(log n) Logarithmic: Binary Search, traversing a balanced BST.\n" +
                    "- O(n) Linear: Looping through an array.\n" +
                    "- O(n log n) Linearithmic: Merge Sort, Quick Sort (avg case).\n" +
                    "- O(n^2) Quadratic: Nested loops, Bubble Sort.\n" +
                    "- O(2^n) Exponential: Recursive Fibonacci without memoization.\n\n",
                    BODY_FONT
            );
            doc.add(cheatSheet);

            doc.add(new Paragraph("Interview Golden Rules:", SUBHEADER_FONT));
            Paragraph rules = new Paragraph(
                    "1. Clarify the Problem: Always ask constraints and edge cases before coding.\n" +
                    "2. Think Out Loud: The interviewer cares about your thought process, not just the final code.\n" +
                    "3. Start Brute Force: Write a naive O(n^2) solution first, then optimize it to O(n) or O(log n).\n" +
                    "4. Dry Run: Walk through your code with an example input to catch bugs.\n\n\n",
                    BODY_FONT
            );
            doc.add(rules);

            Paragraph footer = new Paragraph("End of DSA Notes. Generated for CareerMind AI Students.", FOOTER_FONT);
            footer.setAlignment(Element.ALIGN_CENTER);
            doc.add(footer);

            doc.close();
            return baos.toByteArray();
        } catch (Exception e) {
            e.printStackTrace();
            return new byte[0];
        }
    }

    public byte[] generateSystemDesignGuide() {
        return generateMockGuide("System Design for SDE Roles", "Learn System Design basics — load balancing, caching, databases, and microservices.");
    }

    public byte[] generateAiGuide() {
        return generateMockGuide("AI & Machine Learning Fundamentals", "Introduction to Machine Learning, Supervised Learning, Neural Networks, and NLP Basics.");
    }

    public byte[] generateAptitudeGuide() {
        return generateMockGuide("Aptitude & Reasoning Crash Course", "Solve placement tests on Number Systems, Time & Work, Permutations, and Data Interpretation.");
    }

    public byte[] generateSoftSkillsGuide() {
        return generateMockGuide("Soft Skills & Communication Guide", "Master HR Round interviews, resume building, corporate communications, and negotiation skills.");
    }

    private byte[] generateMockGuide(String titleStr, String desc) {
        try (ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
            Document doc = new Document(PageSize.A4, 50, 50, 50, 50);
            PdfWriter.getInstance(doc, baos);
            doc.open();

            Paragraph title = new Paragraph(titleStr, TITLE_FONT);
            title.setAlignment(Element.ALIGN_CENTER);
            title.setSpacingAfter(15);
            doc.add(title);

            Paragraph subtitle = new Paragraph("A CareerMind AI Premium Placement Notes Guide\n\n\n", SUBTITLE_FONT);
            subtitle.setAlignment(Element.ALIGN_CENTER);
            subtitle.setSpacingAfter(30);
            doc.add(subtitle);

            doc.add(new Paragraph("1. Introduction", HEADER_FONT));
            doc.add(new Paragraph(desc + "\n\n", BODY_FONT));

            doc.add(new Paragraph("2. Core Concepts Covered", HEADER_FONT));
            doc.add(new Paragraph(
                    "- Comprehensive theoretical review for cracking interviews.\n" +
                    "- Practice guides and worksheets structured specifically for placements.\n" +
                    "- Detailed system architectures, questions, answers, and case studies.\n\n",
                    BODY_FONT
            ));

            doc.add(new Paragraph("3. Preparation Strategy", SUBHEADER_FONT));
            doc.add(new Paragraph(
                    "Consistency is key! Spend 1-2 hours daily practicing these concepts. Build real-world analogies, explain them aloud, and run mock test scenarios to build solid confidence for your upcoming rounds.\n\n\n",
                    BODY_FONT
            ));

            Paragraph footer = new Paragraph("End of " + titleStr + ". Generated for CareerMind AI Students.", FOOTER_FONT);
            footer.setAlignment(Element.ALIGN_CENTER);
            doc.add(footer);

            doc.close();
            return baos.toByteArray();
        } catch (Exception e) {
            e.printStackTrace();
            return new byte[0];
        }
    }

    private void addCodeBox(Document doc, String code) throws DocumentException {
        PdfPTable table = new PdfPTable(1);
        table.setWidthPercentage(100);
        
        PdfPCell cell = new PdfPCell(new Paragraph(code, CODE_FONT));
        cell.setBackgroundColor(new Color(243, 244, 246));
        cell.setBorderColor(new Color(229, 231, 235));
        cell.setPadding(12);
        
        table.addCell(cell);
        table.setSpacingAfter(15);
        
        doc.add(table);
    }
}
