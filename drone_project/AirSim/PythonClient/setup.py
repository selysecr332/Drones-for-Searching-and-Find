
from setuptools import setup, find_packages

# Don't import airsim here - it causes circular dependency
# Instead, hardcode the version
setup(
    name='airsim',
    version='1.8.1',
    packages=find_packages(),
    install_requires=[
        'numpy',
        'msgpack-rpc-python',
        'opencv-python',
    ],
    author='Microsoft',
    author_email='airsim@microsoft.com',
    description='Python API for AirSim',
    url='https://github.com/Microsoft/AirSim',
    classifiers=[
        'Development Status :: 4 - Beta',
        'Intended Audience :: Developers',
        'License :: OSI Approved :: MIT License',
        'Programming Language :: Python :: 3',
        'Programming Language :: Python :: 3.6',
        'Programming Language :: Python :: 3.7',
        'Programming Language :: Python :: 3.8',
        'Programming Language :: Python :: 3.9',
        'Programming Language :: Python :: 3.10',
    ],
    python_requires='>=3.6',
)
