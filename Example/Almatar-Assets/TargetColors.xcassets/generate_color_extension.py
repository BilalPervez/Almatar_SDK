#!/usr/bin/env python3
"""
Script to generate Swift UIColor extension from Xcode color assets
"""

import os
import re
from pathlib import Path

def convert_to_camel_case(color_name):
    """Convert color name to camelCase variable name"""
    # Remove .colorset suffix if present
    if color_name.endswith('.colorset'):
        color_name = color_name[:-9]
    
    # Remove 'Color' suffix if present
    if color_name.endswith('Color'):
        color_name = color_name[:-5]
    
    # Split by capital letters and join with camelCase
    parts = re.findall('[A-Z][^A-Z]*', color_name)
    if parts:
        # First part lowercase, rest capitalize first letter
        result = parts[0].lower()
        for part in parts[1:]:
            result += part.capitalize()
        return result
    else:
        return color_name.lower()

def find_all_colors(assets_path):
    """Find all color assets in the directory structure"""
    colors = []
    assets_path = Path(assets_path)
    
    # Walk through all subdirectories
    for root, dirs, files in os.walk(assets_path):
        for dir_name in dirs:
            if dir_name.endswith('.colorset'):
                # Get the relative path from assets root
                rel_path = Path(root).relative_to(assets_path)
                color_name = dir_name
                
                # If it's in a subdirectory, we might want to include the path
                # But for now, let's just use the color name
                colors.append(color_name)
    
    return sorted(colors)

def generate_swift_extension(colors):
    """Generate Swift UIColor extension code"""
    
    # Start of extension
    extension_code = """extension UIColor {
    
"""
    
    # Generate static let properties for each color
    for color_name in colors:
        variable_name = convert_to_camel_case(color_name)
        
        # Remove .colorset suffix for the actual color name
        actual_color_name = color_name[:-9] if color_name.endswith('.colorset') else color_name
        
        extension_code += f"    static let {variable_name}: UIColor = UIColor(named: \"{actual_color_name}\") ?? .clear\n"
    
    # End of extension
    extension_code += "\n}"
    
    return extension_code

def main():
    """Main function"""
    # Get the current directory (where the script is located)
    current_dir = Path(__file__).parent
    
    print(f"Scanning color assets in: {current_dir}")
    
    # Find all colors
    colors = find_all_colors(current_dir)
    
    print(f"Found {len(colors)} color assets:")
    for color in colors:
        print(f"  - {color}")
    
    # Generate Swift extension
    swift_code = generate_swift_extension(colors)
    
    # Write to file
    output_file = current_dir / "UIColor+Generated.swift"
    with open(output_file, 'w') as f:
        f.write(swift_code)
    
    print(f"\nGenerated Swift extension written to: {output_file}")
    print("\nGenerated code:")
    print("=" * 50)
    print(swift_code)

if __name__ == "__main__":
    main()
